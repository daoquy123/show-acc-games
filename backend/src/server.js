const app = require("express")();
const server = require("http").createServer(app);

const config_session = require("./config/config_session");
const config_cros = require("./config/config_cros");
const init_routes = require("./api/index");
const bodyParser = require("body-parser");
const connect_DB = require("./config/connect_DB");

connect_DB();

config_session(app);
config_cros(app);

app.use(bodyParser.urlencoded({ extended: true }));
app.use(bodyParser.json());

init_routes(app);

// Bind to 0.0.0.0 to allow connections from network devices
const host = process.env.HOST === 'localhost' ? '0.0.0.0' : process.env.HOST;
server.listen(process.env.PORT, host, () => {
  console.log(
    `Server listening on: http://${host}:${process.env.PORT}`
  );
  console.log(
    `Access from network: http://${process.env.HOST || 'localhost'}:${process.env.PORT}`
  );
});
