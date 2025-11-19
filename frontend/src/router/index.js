import Vue from "vue";
import VueRouter from "vue-router";

import HomePage from "@/components/HomePage";
import RechargeOnlinePage from "@/components/RechargeOnlinePage";
import AutoAtmRechargePage from "@/components/AutoAtmRechargePage";
import LoginPage from "@/components/LoginPage";
import RegisterPage from "@/components/RegisterPage";
import AccountCategories from "@/components/AccountCategories";
import ListAccountsPage from "@/components/ListAccountsPage";
import DetailAccountPage from "@/components/DetailAccountPage";
import UserAccountPage from "@/components/UserAccountPage";

Vue.use(VueRouter);

const routes = [
  { path: "/", name: "Home", component: HomePage },
  { path: "/recharge", name: "RechargeOnline", component: RechargeOnlinePage },
  {
    path: "/atm-momo",
    name: "AtmMomoRecharge",
    component: AutoAtmRechargePage,
  },
  { path: "/login", name: "Login", component: LoginPage },
  { path: "/register", name: "Register", component: RegisterPage },
  { path: "/account", name: "UserAccountPage", component: UserAccountPage },
  {
    path: "/account-categories/:categoryName",
    name: "AccountCategories",
    component: AccountCategories,
  },
  {
    path: "/account/:typeAccount",
    name: "ListAccountsPage",
    component: ListAccountsPage,
  },
  {
    path: "/detail/:accountID",
    name: "DetailAccountPage",
    component: DetailAccountPage,
  },
  { path: "*", component: HomePage },
];

const router = new VueRouter({
  mode: process.env.IS_MOBILE === 'true' ? "hash" : "history",
  base: process.env.BASE_URL,
  routes,
});

export default router;
