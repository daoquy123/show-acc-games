const { remote } = require('webdriverio');
const fs = require('fs');
const path = require('path');

// Đọc test cases từ CSV
function parseTestCases() {
  const csvPath = path.join(__dirname, '..', 'test_cases_register.csv');
  const csvContent = fs.readFileSync(csvPath, 'utf-8');
  const lines = csvContent.split('\n').filter(line => line.trim());

  const testCases = [];

  // Bỏ qua header (dòng đầu tiên)
  for (let i = 1; i < lines.length; i++) {
    const line = lines[i];
    if (!line.trim()) continue;

    // Parse CSV (xử lý các trường có dấu ngoặc kép)
    const parts = [];
    let current = '';
    let inQuotes = false;

    for (let j = 0; j < line.length; j++) {
      const char = line[j];
      if (char === '"') {
        inQuotes = !inQuotes;
      } else if (char === ',' && !inQuotes) {
        parts.push(current.trim());
        current = '';
      } else {
        current += char;
      }
    }
    parts.push(current.trim());

    if (parts.length < 7) continue;

    const testCase = {
      id: parts[0],
      name: parts[1],
      category: parts[2],
      priority: parts[3],
      inputData: parts[4],
      expectedResult: parts[5],
      testType: parts[6]
    };

    // Parse input data
    const inputMatch = testCase.inputData.match(/name_account:\s*"([^"]*)",\s*phone_number:\s*"([^"]*)",\s*password:\s*"([^"]*)",\s*re_password:\s*"([^"]*)"/);
    if (inputMatch) {
      testCase.data = {
        name_account: inputMatch[1],
        phone_number: inputMatch[2],
        password: inputMatch[3],
        re_password: inputMatch[4]
      };
    }

    testCases.push(testCase);
  }

  return testCases;
}

// Helper function để pause với thông báo (giúp người dùng thấy thao tác trên emulator)
async function pauseWithMessage(driver, ms, message = '') {
  if (message) {
    console.log(`⏸️  ${message} (đợi ${ms}ms để quan sát...)`);
  }
  await driver.pause(ms);
}

// Appium capabilities
const capabilities = {
  platformName: 'Android',
  'appium:deviceName': 'Android Emulator',
  // platformVersion: Bỏ để Appium tự động detect version từ emulator
  'appium:app': path.join(__dirname, '..', 'frontend', 'android', 'app', 'build', 'outputs', 'apk', 'debug', 'app-debug.apk'),
  'appium:appPackage': 'com.shopaccgame.app', // Package name của app
  'appium:appActivity': '.MainActivity', // Main activity
  'appium:automationName': 'UiAutomator2',
  'appium:noReset': false, // Reset app data trước khi chạy
  'appium:fullReset': false, // Không xóa app, chỉ reset data
  'appium:newCommandTimeout': 300,
  'appium:autoGrantPermissions': true,
  'appium:autoLaunch': true, // Đảm bảo app tự động mở (mặc định là true)
  // Tùy chọn để hiển thị thao tác rõ hơn
  'appium:animationTimeout': 500, // Thời gian chờ animation
  'appium:waitForIdleTimeout': 1000 // Chờ UI idle
};

// Helper functions
async function waitForElement(driver, locator, timeout = 10000) {
  const element = await driver.$(locator);
  await element.waitForDisplayed({ timeout });
  return element;
}

async function findElementByText(driver, text) {
  return await driver.$(`//*[@text="${text}"]`);
}

async function findElementByXPath(driver, xpath) {
  return await driver.$(xpath);
}

async function navigateToRegister(driver) {
  console.log('Bắt đầu điều hướng đến trang đăng ký...');

  // Đảm bảo đang ở WebView context
  try {
    const currentContext = await driver.getContext();
    if (!currentContext.includes('WEBVIEW') && !currentContext.includes('webview')) {
      const contexts = await driver.getContexts();
      const webViewContext = contexts.find(ctx => ctx.includes('WEBVIEW') || ctx.includes('webview'));
      if (webViewContext) {
        await driver.switchContext(webViewContext);
        await pauseWithMessage(driver, 2000, 'Đã chuyển sang WebView context');
      }
    }
  } catch (e) {
    console.log('Lỗi khi kiểm tra context:', e.message);
  }

  // Lấy page source để debug
  try {
    const pageSource = await driver.getPageSource();
    console.log('Page source length:', pageSource.length);

    // Kiểm tra xem đã ở trang register chưa
    if (pageSource.includes('Đăng ký tài khoản') || (pageSource.includes('Đăng ký') && pageSource.includes('Tên tài khoản'))) {
      console.log('✅ Đã ở trang đăng ký rồi');
      return true;
    }
  } catch (e) {
    console.log('Lỗi khi lấy page source:', e.message);
  }

  // Thử điều hướng bằng URL trực tiếp (WebView)
  try {
    console.log('Thử điều hướng bằng URL...');
    await driver.url('http://localhost/#/register');
    await pauseWithMessage(driver, 3000, 'Đang điều hướng đến trang đăng ký');

    // Kiểm tra lại
    const pageSourceAfter = await driver.getPageSource();
    if (pageSourceAfter.includes('Đăng ký tài khoản')) {
      console.log('✅ Đã điều hướng đến trang đăng ký bằng URL');
      return true;
    }
  } catch (e) {
    console.log('Không thể điều hướng bằng URL:', e.message);
  }

  // Thử nhiều cách để tìm nút/link đăng ký
  const registerSelectors = [
    // CSS selectors cho WebView
    'a[href*="register"]',
    'router-link[to*="register"]',
    '.btn-create-new',
    'div.btn-create-new',
    'a:contains("Đăng ký")',
    'a:contains("Tạo tài khoản")',
    // XPath cho Android native
    '//*[@text="Đăng ký"]',
    '//*[@text="ĐĂNG KÝ"]',
    '//*[@text="Tạo tài khoản"]',
    '//*[contains(@text, "Đăng ký")]',
    '//*[contains(@text, "ĐĂNG KÝ")]',
    '//android.widget.Button[@text="Đăng ký"]',
    '//android.widget.TextView[@text="Đăng ký"]',
    '//*[@content-desc="Đăng ký"]'
  ];

  for (const selector of registerSelectors) {
    try {
      console.log(`Thử selector: ${selector}`);
      const element = await driver.$(selector);
      if (await element.isDisplayed()) {
        console.log(`✅ Tìm thấy element bằng selector: ${selector}`);
        await element.scrollIntoView();
        await pauseWithMessage(driver, 1000, 'Đang cuộn đến element');
        await element.click();
        await pauseWithMessage(driver, 2000, 'Đã click element - đang đợi phản hồi');
        return true;
      }
    } catch (e) {
      console.log(`  - Selector "${selector}" không tìm thấy: ${e.message}`);
      continue;
    }
  }

  // Thử tìm bằng text content
  try {
    console.log('Thử tìm link bằng text...');
    const links = await driver.$$('a, router-link, div');
    for (const link of links) {
      try {
        const text = await link.getText();
        if (text && (text.includes('Đăng ký') || text.includes('Tạo tài khoản'))) {
          console.log(`✅ Tìm thấy link bằng text: "${text}"`);
          await link.scrollIntoView();
          await pauseWithMessage(driver, 1000, 'Đang cuộn đến link đăng ký');
          await link.click();
          await pauseWithMessage(driver, 2000, 'Đã click link - đang chờ chuyển trang');
          return true;
        }
      } catch (e) {
        continue;
      }
    }
  } catch (e) {
    console.log('Lỗi khi tìm bằng text:', e.message);
  }

  console.log('❌ Không tìm thấy cách điều hướng đến trang đăng ký');
  return false;
}

// Helper function để điền input với nhiều cách thử
async function fillInputField(driver, selectors, value, fieldName) {
  console.log(`\n📝 Đang điền ${fieldName}: "${value}"`);

  // Thử từng selector
  for (const selector of selectors) {
    try {
      console.log(`  Thử selector: ${selector}`);
      const input = await driver.$(selector);

      // Đợi element visible và enabled
      await input.waitForDisplayed({ timeout: 3000 });
      await input.waitForEnabled({ timeout: 2000 });

      // Scroll vào view
      try {
        await input.scrollIntoView();
        await pauseWithMessage(driver, 500, `Đang scroll đến ${fieldName}`);
      } catch (e) {
        console.log(`  Không thể scroll: ${e.message}`);
      }

      // Đợi một chút để element stable
      await driver.pause(300);

      // Clear và điền
      await input.clearValue();
      await pauseWithMessage(driver, 300, `Đã clear ${fieldName}`);
      await input.setValue(value);
      await pauseWithMessage(driver, 1000, `Đã điền ${fieldName}: ${value}`);

      // Verify đã điền thành công
      try {
        const actualValue = await input.getValue();
        if (actualValue === value || actualValue.includes(value)) {
          console.log(`  ✅ Đã điền thành công ${fieldName} bằng selector: ${selector}`);
          return true;
        } else {
          console.log(`  ⚠️ Giá trị không khớp. Expected: ${value}, Got: ${actualValue}`);
        }
      } catch (e) {
        console.log(`  ⚠️ Không thể verify giá trị: ${e.message}`);
      }

      console.log(`  ✅ Đã điền ${fieldName} bằng selector: ${selector}`);
      return true;
    } catch (e) {
      console.log(`  - Selector "${selector}" không work: ${e.message}`);
      continue;
    }
  }

  return false;
}

// Helper function để điền bằng JavaScript injection (fallback)
async function fillInputByJS(driver, selector, value, fieldName) {
  try {
    console.log(`  Thử JavaScript injection cho ${fieldName}...`);
    await driver.execute((sel, val) => {
      const input = document.querySelector(sel);
      if (input) {
        input.value = val;
        input.dispatchEvent(new Event('input', { bubbles: true }));
        input.dispatchEvent(new Event('change', { bubbles: true }));
        return true;
      }
      return false;
    }, selector, value);
    await pauseWithMessage(driver, 1000, `Đã điền ${fieldName} bằng JavaScript`);
    console.log(`  ✅ Đã điền ${fieldName} bằng JavaScript injection`);
    return true;
  } catch (e) {
    console.log(`  - JavaScript injection không work: ${e.message}`);
    return false;
  }
}

async function fillRegisterForm(driver, data) {
  console.log('\n========================================');
  console.log('BẮT ĐẦU ĐIỀN FORM');
  console.log('========================================');
  console.log('Data:', JSON.stringify(data, null, 2));

  // Chụp screenshot trước khi điền
  try {
    await driver.saveScreenshot('./screenshot-before-fill.png');
    console.log('✅ Đã chụp screenshot trước khi điền');
  } catch (e) {
    console.log('⚠️ Không thể chụp screenshot:', e.message);
  }

  // Đảm bảo đang ở WebView context
  try {
    const currentContext = await driver.getContext();
    console.log('Current context:', currentContext);
    if (!currentContext.includes('WEBVIEW') && !currentContext.includes('webview')) {
      console.log('⚠️ Không ở WebView context, thử switch lại...');
      const contexts = await driver.getContexts();
      console.log('Available contexts:', contexts);
      const webViewContext = contexts.find(ctx => ctx.includes('WEBVIEW') || ctx.includes('webview'));
      if (webViewContext) {
        await driver.switchContext(webViewContext);
        await pauseWithMessage(driver, 3000, 'Đã chuyển sang WebView context');
      } else {
        console.log('❌ Không tìm thấy WebView context!');
        // Thử đợi thêm
        for (let i = 0; i < 5; i++) {
          await driver.pause(2000);
          const contexts2 = await driver.getContexts();
          const webViewContext2 = contexts2.find(ctx => ctx.includes('WEBVIEW') || ctx.includes('webview'));
          if (webViewContext2) {
            await driver.switchContext(webViewContext2);
            await pauseWithMessage(driver, 3000, 'Đã chuyển sang WebView context (retry)');
            break;
          }
        }
      }
    }
  } catch (e) {
    console.log('Lỗi khi kiểm tra context:', e.message);
  }

  // Chờ form load - kiểm tra xem form đã có chưa
  console.log('\nĐang chờ form load...');
  let formReady = false;
  for (let i = 0; i < 10; i++) {
    try {
      const pageSource = await driver.getPageSource();
      if (pageSource.includes('Nhập tên tài khoản') || pageSource.includes('Đăng ký tài khoản')) {
        console.log(`✅ Form đã load (lần thử ${i + 1})`);
        formReady = true;
        break;
      }
    } catch (e) {
      console.log(`Lần thử ${i + 1}: ${e.message}`);
    }
    await driver.pause(1000);
  }

  if (!formReady) {
    console.log('⚠️ Form có thể chưa load hoàn toàn, tiếp tục thử...');
  }

  await pauseWithMessage(driver, 2000, 'Đang chờ form ổn định');

  // Tìm tất cả input fields trong WebView
  let inputs = [];
  try {
    // Thử tìm bằng CSS selector (WebView)
    inputs = await driver.$$('input');
    console.log(`✅ Tìm thấy ${inputs.length} input fields trong WebView`);

    // Log thông tin về các inputs
    for (let i = 0; i < Math.min(inputs.length, 4); i++) {
      try {
        const placeholder = await inputs[i].getAttribute('placeholder');
        const type = await inputs[i].getAttribute('type');
        console.log(`  Input[${i}]: type=${type}, placeholder="${placeholder}"`);
      } catch (e) {
        console.log(`  Input[${i}]: không thể lấy thông tin`);
      }
    }
  } catch (e) {
    console.log('Không tìm thấy input bằng CSS selector:', e.message);
    // Fallback: thử XPath Android
    try {
      inputs = await driver.$$('//android.widget.EditText');
      console.log(`Tìm thấy ${inputs.length} EditText fields (Android native)`);
    } catch (e2) {
      console.log('Không tìm thấy input fields:', e2.message);
    }
  }

  // Điền tên tài khoản
  if (data.name_account) {
    const selectors = [
      'input[placeholder="Nhập tên tài khoản"]',
      'input[placeholder*="tên tài khoản"]',
      'input[type="text"]:first-of-type',
      'input[type="text"]',
      '//android.widget.EditText[@hint="Nhập tên tài khoản"]',
      '//android.widget.EditText[1]'
    ];

    let filled = await fillInputField(driver, selectors, data.name_account, 'Tên tài khoản');

    // Fallback: dùng index
    if (!filled && inputs.length > 0) {
      try {
        console.log('  Thử điền bằng index (input đầu tiên)');
        await inputs[0].waitForDisplayed({ timeout: 3000 });
        await inputs[0].scrollIntoView();
        await driver.pause(300);
        await inputs[0].clearValue();
        await inputs[0].setValue(data.name_account);
        await pauseWithMessage(driver, 1000, `Đã điền tên tài khoản (bằng index)`);
        console.log('  ✅ Đã điền tên tài khoản (bằng index)');
        filled = true;
      } catch (e) {
        console.log('  - Lỗi khi điền bằng index:', e.message);
      }
    }

    // Fallback: JavaScript injection
    if (!filled) {
      filled = await fillInputByJS(driver, 'input[placeholder="Nhập tên tài khoản"]', data.name_account, 'Tên tài khoản');
      if (!filled) {
        filled = await fillInputByJS(driver, 'input[type="text"]:first-of-type', data.name_account, 'Tên tài khoản');
      }
    }

    if (!filled) {
      console.log('  ❌ Không thể điền tên tài khoản với bất kỳ phương pháp nào!');
    }
  }

  // Điền số điện thoại
  if (data.phone_number) {
    const selectors = [
      'input[placeholder="Nhập số điện thoại"]',
      'input[placeholder*="số điện thoại"]',
      'input[type="number"]',
      'input[type="tel"]',
      '//android.widget.EditText[@hint="Nhập số điện thoại"]',
      '//android.widget.EditText[2]'
    ];

    let filled = await fillInputField(driver, selectors, data.phone_number, 'Số điện thoại');

    // Fallback: dùng index
    if (!filled && inputs.length > 1) {
      try {
        console.log('  Thử điền bằng index (input thứ 2)');
        await inputs[1].waitForDisplayed({ timeout: 3000 });
        await inputs[1].scrollIntoView();
        await driver.pause(300);
        await inputs[1].clearValue();
        await inputs[1].setValue(data.phone_number);
        await pauseWithMessage(driver, 1000, `Đã điền số điện thoại (bằng index)`);
        console.log('  ✅ Đã điền số điện thoại (bằng index)');
        filled = true;
      } catch (e) {
        console.log('  - Lỗi khi điền bằng index:', e.message);
      }
    }

    // Fallback: JavaScript injection
    if (!filled) {
      filled = await fillInputByJS(driver, 'input[placeholder="Nhập số điện thoại"]', data.phone_number, 'Số điện thoại');
      if (!filled) {
        filled = await fillInputByJS(driver, 'input[type="number"]', data.phone_number, 'Số điện thoại');
      }
    }

    if (!filled) {
      console.log('  ❌ Không thể điền số điện thoại với bất kỳ phương pháp nào!');
    }
  }

  // Điền mật khẩu
  if (data.password) {
    const selectors = [
      'input[placeholder="Nhập mật khẩu"][type="password"]',
      'input[placeholder*="mật khẩu"][type="password"]',
      'input[type="password"]:first-of-type',
      'input[type="password"]:nth-of-type(1)',
      'input[type="password"]',
      '//android.widget.EditText[@hint="Nhập mật khẩu"]',
      '//android.widget.EditText[3]'
    ];

    let filled = await fillInputField(driver, selectors, data.password, 'Mật khẩu');

    // Fallback: tìm input password đầu tiên
    if (!filled && inputs.length > 0) {
      try {
        console.log('  Thử tìm input password đầu tiên...');
        const passwordInputs = [];
        for (let i = 0; i < inputs.length; i++) {
          try {
            const type = await inputs[i].getAttribute('type');
            if (type === 'password') {
              passwordInputs.push(inputs[i]);
            }
          } catch { }
        }
        if (passwordInputs.length > 0) {
          console.log(`  Tìm thấy ${passwordInputs.length} input password`);
          await passwordInputs[0].waitForDisplayed({ timeout: 3000 });
          await passwordInputs[0].scrollIntoView();
          await driver.pause(300);
          await passwordInputs[0].clearValue();
          await passwordInputs[0].setValue(data.password);
          await pauseWithMessage(driver, 1000, 'Đã điền mật khẩu (bằng index)');
          console.log('  ✅ Đã điền mật khẩu (bằng index)');
          filled = true;
        }
      } catch (e) {
        console.log('  - Lỗi khi điền bằng index:', e.message);
      }
    }

    // Fallback: JavaScript injection
    if (!filled) {
      filled = await fillInputByJS(driver, 'input[placeholder="Nhập mật khẩu"]', data.password, 'Mật khẩu');
      if (!filled) {
        filled = await fillInputByJS(driver, 'input[type="password"]:first-of-type', data.password, 'Mật khẩu');
      }
    }

    if (!filled) {
      console.log('  ❌ Không thể điền mật khẩu với bất kỳ phương pháp nào!');
    }
  }

  // Điền nhập lại mật khẩu
  if (data.re_password) {
    const selectors = [
      'input[placeholder="Nhập lại mật khẩu"][type="password"]',
      'input[placeholder*="Nhập lại mật khẩu"]',
      'input[type="password"]:last-of-type',
      'input[type="password"]:nth-of-type(2)',
      'input[type="password"]:nth-child(2)',
      '//android.widget.EditText[@hint="Nhập lại mật khẩu"]',
      '//android.widget.EditText[4]'
    ];

    let filled = await fillInputField(driver, selectors, data.re_password, 'Nhập lại mật khẩu');

    // Fallback: tìm input password thứ 2
    if (!filled && inputs.length > 0) {
      try {
        console.log('  Thử tìm input password thứ 2...');
        const passwordInputs = [];
        for (let i = 0; i < inputs.length; i++) {
          try {
            const type = await inputs[i].getAttribute('type');
            if (type === 'password') {
              passwordInputs.push(inputs[i]);
            }
          } catch { }
        }
        if (passwordInputs.length > 1) {
          console.log(`  Tìm thấy ${passwordInputs.length} input password, dùng input thứ 2`);
          await passwordInputs[1].waitForDisplayed({ timeout: 3000 });
          await passwordInputs[1].scrollIntoView();
          await driver.pause(300);
          await passwordInputs[1].clearValue();
          await passwordInputs[1].setValue(data.re_password);
          await pauseWithMessage(driver, 1000, 'Đã điền nhập lại mật khẩu (bằng index)');
          console.log('  ✅ Đã điền nhập lại mật khẩu (bằng index)');
          filled = true;
        }
      } catch (e) {
        console.log('  - Lỗi khi điền bằng index:', e.message);
      }
    }

    // Fallback: JavaScript injection
    if (!filled) {
      filled = await fillInputByJS(driver, 'input[placeholder="Nhập lại mật khẩu"]', data.re_password, 'Nhập lại mật khẩu');
      if (!filled) {
        filled = await fillInputByJS(driver, 'input[type="password"]:last-of-type', data.re_password, 'Nhập lại mật khẩu');
      }
    }

    if (!filled) {
      console.log('  ❌ Không thể điền nhập lại mật khẩu với bất kỳ phương pháp nào!');
    }
  }

  // Chụp screenshot sau khi điền
  try {
    await driver.saveScreenshot('./screenshot-after-fill.png');
    console.log('Đã chụp screenshot sau khi điền form');
  } catch (e) { }
}

async function clickRegisterButton(driver) {
  console.log('Đang tìm nút Đăng ký...');

  // Đảm bảo đang ở WebView context
  try {
    const currentContext = await driver.getContext();
    if (!currentContext.includes('WEBVIEW') && !currentContext.includes('webview')) {
      const contexts = await driver.getContexts();
      const webViewContext = contexts.find(ctx => ctx.includes('WEBVIEW') || ctx.includes('webview'));
      if (webViewContext) {
        await driver.switchContext(webViewContext);
        await pauseWithMessage(driver, 1500, 'Đã chuyển sang WebView context');
      }
    }
  } catch (e) {
    console.log('Lỗi khi kiểm tra context:', e.message);
  }

  const buttonSelectors = [
    // CSS selectors cho WebView
    'div.btn-login',
    '.btn-login',
    'div[class*="btn-login"]',
    'button:contains("Đăng ký")',
    'div:contains("Đăng ký")',
    // XPath cho Android native
    '//*[@text="Đăng ký"]',
    '//*[@text="ĐĂNG KÝ"]',
    '//android.widget.Button[@text="Đăng ký"]',
    '//android.view.View[@clickable="true" and contains(@text, "Đăng ký")]',
    '//*[contains(@text, "Đăng ký")]'
  ];

  for (const selector of buttonSelectors) {
    try {
      console.log(`Thử selector: ${selector}`);
      const button = await driver.$(selector);
      if (await button.isDisplayed()) {
        console.log(`✅ Tìm thấy nút bằng selector: ${selector}`);
        // Scroll vào view nếu cần
        try {
          await button.scrollIntoView();
          await pauseWithMessage(driver, 1000, 'Đang cuộn đến nút Đăng ký');
        } catch (e) { }

        await button.click();
        await pauseWithMessage(driver, 3000, 'Đã click nút Đăng ký - đang đợi kết quả');
        console.log('✅ Đã click nút Đăng ký');
        return true;
      }
    } catch (e) {
      console.log(`  - Selector "${selector}" không tìm thấy: ${e.message}`);
      continue;
    }
  }

  // Thử tìm bằng text content (WebView)
  try {
    console.log('Thử tìm nút bằng text "Đăng ký"...');
    const buttons = await driver.$$('div, button');
    for (const btn of buttons) {
      try {
        const text = await btn.getText();
        if (text && (text.includes('Đăng ký') || text.includes('ĐĂNG KÝ'))) {
          console.log(`✅ Tìm thấy nút bằng text: "${text}"`);
          await btn.scrollIntoView();
          await pauseWithMessage(driver, 1000, 'Đang cuộn đến nút');
          await btn.click();
          await pauseWithMessage(driver, 3000, 'Đã click nút - đang đợi kết quả');
          console.log('✅ Đã click nút Đăng ký (bằng text)');
          return true;
        }
      } catch (e) {
        continue;
      }
    }
  } catch (e) {
    console.log('Lỗi khi tìm bằng text:', e.message);
  }

  // Thử tìm bằng tọa độ (fallback)
  try {
    console.log('Thử tìm nút bằng tọa độ...');
    const pageSource = await driver.getPageSource();
    if (pageSource.includes('Đăng ký')) {
      // Tìm tất cả clickable elements
      const clickables = await driver.$$('//*[@clickable="true"]');
      for (const elem of clickables) {
        const text = await elem.getText();
        if (text && text.includes('Đăng ký')) {
          await elem.click();
          await pauseWithMessage(driver, 3000, 'Đã click element - đang đợi kết quả');
          return true;
        }
      }
    }
  } catch (e) {
    console.log('Lỗi khi tìm nút bằng tọa độ:', e.message);
  }

  console.log('⚠️ Không tìm thấy nút Đăng ký');

  // Chụp screenshot để debug
  try {
    await driver.saveScreenshot('./screenshot-button-not-found.png');
    console.log('Đã chụp screenshot: screenshot-button-not-found.png');

    // Lưu page source
    const pageSource = await driver.getPageSource();
    fs.writeFileSync('./page-source-button-not-found.xml', pageSource);
    console.log('Đã lưu page source: page-source-button-not-found.xml');
  } catch (e) {
    console.log('Không thể chụp screenshot:', e.message);
  }

  return false;
}

async function checkErrorMessage(driver, expectedError) {
  await pauseWithMessage(driver, 1500, 'Đang kiểm tra thông báo lỗi');

  // Lấy toàn bộ text trên màn hình
  const pageSource = await driver.getPageSource();

  // Kiểm tra xem có chứa error message không
  if (expectedError && pageSource.includes(expectedError)) {
    return true;
  }

  // Tìm các element error message
  try {
    const errorElements = await driver.$$('//*[contains(@text, "Vui lòng") or contains(@text, "lỗi") or contains(@text, "không")]');
    for (const element of errorElements) {
      const text = await element.getText();
      if (text && expectedError && text.includes(expectedError.split(':')[1]?.trim() || expectedError)) {
        return true;
      }
    }
  } catch (e) {
    // Ignore
  }

  return false;
}

async function checkSuccess(driver) {
  await pauseWithMessage(driver, 2500, 'Đang kiểm tra kết quả đăng ký');

  // Kiểm tra xem có chuyển đến trang login không
  try {
    const loginTitle = await findElementByText(driver, 'Đăng nhập');
    if (await loginTitle.isDisplayed()) {
      return true;
    }
  } catch (e) {
    // Ignore
  }

  // Kiểm tra alert/notification thành công
  const pageSource = await driver.getPageSource();
  if (pageSource.includes('thành công') || pageSource.includes('Tạo tài khoản')) {
    return true;
  }

  return false;
}

// Main test function
async function runTests() {
  const testCases = parseTestCases();
  const args = process.argv.slice(2);
  const testId = args.find(arg => arg.startsWith('--test='))?.split('=')[1];
  const runAll = args.includes('--all');

  let driver;

  try {
    // Kết nối Appium
    console.log('Đang kết nối Appium...');
    driver = await remote({
      hostname: 'localhost',
      port: 4723,
      path: '/',
      capabilities: capabilities
    });

    console.log('Đã kết nối Appium thành công');
    console.log('Appium sẽ tự động cài đặt và mở app...');
    console.log('Đang chờ app khởi động...');
    await pauseWithMessage(driver, 5000, 'Đang chờ app khởi động hoàn toàn');

    // Kiểm tra app đã mở chưa
    try {
      const currentPackage = await driver.getCurrentPackage();
      console.log(`✅ App đã được mở: ${currentPackage}`);
      if (currentPackage !== 'com.shopaccgame.app') {
        console.log('⚠️ Cảnh báo: App package không khớp!');
      }
    } catch (e) {
      console.log('⚠️ Không thể kiểm tra package hiện tại:', e.message);
    }

    // Chụp screenshot để debug
    try {
      await driver.saveScreenshot('./screenshot-initial.png');
      console.log('Đã chụp screenshot: screenshot-initial.png');
    } catch (e) {
      console.log('Không thể chụp screenshot:', e.message);
    }

    // Lấy page source để debug
    try {
      const pageSource = await driver.getPageSource();
      console.log('Page source length:', pageSource.length);
      // Lưu page source để xem
      fs.writeFileSync('./page-source-initial.xml', pageSource);
      console.log('Đã lưu page source: page-source-initial.xml');
    } catch (e) {
      console.log('Không thể lấy page source:', e.message);
    }

    // Switch sang WebView context (BẮT BUỘC cho Capacitor app)
    let switchedToWebView = false;
    let maxRetries = 10;
    let retryCount = 0;

    while (!switchedToWebView && retryCount < maxRetries) {
      try {
        const contexts = await driver.getContexts();
        console.log(`Lần thử ${retryCount + 1}: Available contexts:`, contexts);

        // Tìm WebView context
        const webViewContext = contexts.find(ctx => ctx.includes('WEBVIEW') || ctx.includes('webview'));
        if (webViewContext) {
          console.log('✅ Tìm thấy WebView context:', webViewContext);
          await driver.switchContext(webViewContext);
          await pauseWithMessage(driver, 3000, 'Đã chuyển sang WebView - đang chờ load');

          // Xác nhận đã switch thành công
          const currentContext = await driver.getContext();
          console.log('✅ Đã chuyển sang context:', currentContext);
          switchedToWebView = true;
        } else {
          console.log(`⏳ Chưa có WebView context, đợi thêm... (${retryCount + 1}/${maxRetries})`);
          await pauseWithMessage(driver, 2000, 'Đang đợi WebView context xuất hiện');
          retryCount++;
        }
      } catch (e) {
        console.log('Lỗi khi switch context:', e.message);
        await pauseWithMessage(driver, 1000, 'Đang retry switch context');
        retryCount++;
      }
    }

    if (!switchedToWebView) {
      console.log('⚠️ Cảnh báo: Không thể switch sang WebView context!');
      console.log('Thử tiếp tục với NATIVE_APP context...');
    }

    // Điều hướng đến trang đăng ký
    console.log('Đang điều hướng đến trang đăng ký...');
    await navigateToRegister(driver);
    await pauseWithMessage(driver, 2000, 'Đã điều hướng - đang kiểm tra trang đăng ký');

    // Chụp screenshot sau khi navigate
    try {
      await driver.saveScreenshot('./screenshot-after-navigate.png');
      console.log('Đã chụp screenshot: screenshot-after-navigate.png');
    } catch (e) {
      console.log('Không thể chụp screenshot:', e.message);
    }

    const results = [];
    const testsToRun = testId ? testCases.filter(tc => tc.id === testId) : (runAll ? testCases : testCases);

    for (const testCase of testsToRun) {
      console.log(`\n========================================`);
      console.log(`Test: ${testCase.id} - ${testCase.name}`);
      console.log(`========================================`);

      try {
        // Điều hướng lại đến trang register nếu cần
        await navigateToRegister(driver);
        await pauseWithMessage(driver, 2000, 'Đã điều hướng đến trang đăng ký');

        // Điền form
        console.log('Đang điền form...');
        await fillRegisterForm(driver, testCase.data || {});
        await pauseWithMessage(driver, 2000, 'Đã điền xong form - kiểm tra lại');

        // Click nút Đăng ký
        console.log('Đang click nút Đăng ký...');
        const clicked = await clickRegisterButton(driver);
        if (clicked) {
          console.log('✅ Đã click nút Đăng ký thành công');
        } else {
          console.log('⚠️ Không thể click nút Đăng ký');
        }
        await pauseWithMessage(driver, 3000, 'Đang đợi phản hồi từ server');

        // Chụp screenshot sau khi click
        try {
          const screenshotName = `./screenshot-after-click-${testCase.id}.png`;
          await driver.saveScreenshot(screenshotName);
          console.log(`Đã chụp screenshot: ${screenshotName}`);
        } catch (e) {
          console.log('Không thể chụp screenshot:', e.message);
        }

        // Kiểm tra kết quả
        let passed = false;
        let actualResult = '';

        if (testCase.testType === 'Positive') {
          // Test case thành công
          passed = await checkSuccess(driver);
          actualResult = passed ? 'Đăng ký thành công' : 'Đăng ký thất bại';
        } else {
          // Test case lỗi
          const expectedError = testCase.expectedResult.split(':')[1]?.trim() || testCase.expectedResult;
          passed = await checkErrorMessage(driver, expectedError);
          actualResult = passed ? `Hiển thị lỗi: ${expectedError}` : 'Không hiển thị lỗi mong đợi';
        }

        const result = {
          testCase: testCase.id,
          name: testCase.name,
          passed: passed,
          expected: testCase.expectedResult,
          actual: actualResult
        };

        results.push(result);

        console.log(`Kết quả: ${passed ? '✅ PASS' : '❌ FAIL'}`);
        console.log(`Expected: ${testCase.expectedResult}`);
        console.log(`Actual: ${actualResult}`);

        // Chụp screenshot kết quả
        try {
          const screenshotName = `./screenshot-result-${testCase.id}.png`;
          await driver.saveScreenshot(screenshotName);
          console.log(`Đã chụp screenshot kết quả: ${screenshotName}`);
        } catch (e) {
          console.log('Không thể chụp screenshot:', e.message);
        }

        // Reset app nếu cần (cho test case tiếp theo)
        if (testCase !== testsToRun[testsToRun.length - 1]) {
          await pauseWithMessage(driver, 2000, 'Chuẩn bị cho test case tiếp theo');
          // Có thể cần reset hoặc quay lại
        }

      } catch (error) {
        console.error(`Lỗi khi chạy test ${testCase.id}:`, error.message);
        results.push({
          testCase: testCase.id,
          name: testCase.name,
          passed: false,
          expected: testCase.expectedResult,
          actual: `Error: ${error.message}`
        });
      }
    }

    // In kết quả tổng hợp
    console.log('\n\n========================================');
    console.log('KẾT QUẢ TỔNG HỢP');
    console.log('========================================');
    const passedCount = results.filter(r => r.passed).length;
    const totalCount = results.length;
    console.log(`Tổng số test: ${totalCount}`);
    console.log(`Passed: ${passedCount}`);
    console.log(`Failed: ${totalCount - passedCount}`);
    console.log(`Tỷ lệ: ${((passedCount / totalCount) * 100).toFixed(2)}%`);
    console.log('\nChi tiết:');
    results.forEach(r => {
      console.log(`${r.passed ? '✓' : '✗'} ${r.testCase}: ${r.name}`);
      if (!r.passed) {
        console.log(`  Expected: ${r.expected}`);
        console.log(`  Actual: ${r.actual}`);
      }
    });

  } catch (error) {
    console.error('Lỗi:', error);
  } finally {
    if (driver) {
      await driver.deleteSession();
    }
  }
}

// Chạy tests
if (require.main === module) {
  runTests().catch(console.error);
}

module.exports = { runTests, parseTestCases };


