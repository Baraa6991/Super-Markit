// // ignore_for_file: file_names

// class Urls {
//   static String ip = "192.168.1.3";
//   // static String baseUrl = "http://$ip:8000/api";
//   static String baseUrl = "https://super-market-liard.vercel.app/api/api";
//   static String register = '$baseUrl/users/register';
//   static String sendveryfi = '$baseUrl/users/emailVerify';
//   static String login = '$baseUrl/users/login';
//   static String forgetPassword = '$baseUrl/users/forgetPassword';
//   static String veryfiyForReset = '$baseUrl/users/resetPassword';
//   static String AddCatogary = '$baseUrl/categories';
//   static String fatchCatogary = '$baseUrl/categories';
//   static String addClassification = '$baseUrl/classifications';
//   static String addProduct = '$baseUrl/AllDetails';
//   static String facheClassification = '$baseUrl/classifications';
//   static String addOwnar = '$baseUrl/owners';
//   static String getOwnar = '$baseUrl/owners';
//   static String receipts = '$baseUrl/receipts';
//   static String addpayment = '$baseUrl/receiptPayment';
//   static String UpdatePayment = '$baseUrl/receiptPayment';
//   static String addReceipts = '$baseUrl/ReceiptWithAllDetails';
//   static String getDiptor = '$baseUrl/debtors';
//   static String profile = '$baseUrl/users/profile';
//   static String updateprofile = '$baseUrl/users/update';
//   static String logout = '$baseUrl/users/logout';
//   static String addDebtors = '$baseUrl/debtors';
//   static String addDen = '$baseUrl/WithDebtor';
//   static String getAllNotifications = '$baseUrl/notifications';
//   static String readAllNotifications = '$baseUrl/notifications';
//   static getAllProductHome() {
//     return '$baseUrl/products';
//   }

//   static deletCatogary(int id) {
//     return '$baseUrl/categories/$id';
//   }

//   static deletClassification(int id) {
//     return '$baseUrl/classifications/$id';
//   }

//   static deletProduct(int id) {
//     return '$baseUrl/products/$id';
//   }

//   static editCatogary(int id) {
//     return '$baseUrl/categories/$id';
//   }

//   static editClassification(int id) {
//     return '$baseUrl/classifications/$id';
//   }

//   static editProduct(int id) {
//     return '$baseUrl/AllDetails/$id';
//   }

//   static editCenter(int id) {
//     return '$baseUrl/owners/$id';
//   }

//   static deletCenter(int id) {
//     return '$baseUrl/owners/$id';
//   }

//   static deletPayment(int id) {
//     return '$baseUrl/receiptPayment/$id';
//   }

//   static editDen(int id) {
//     return '$baseUrl/debts/$id';
//   }

//   static deleteDen(int id) {
//     return '$baseUrl/debts/$id';
//   }

//   static deleteDebtore(int id) {
//     return '$baseUrl/debtors/$id';
//   }

//   static editDebtore(int id) {
//     return '$baseUrl/debtors/$id';
//   }

//   static editReceipts(int id) {
//     return '$baseUrl/receipts/$id';
//   }

//   static deleteReceipts(int id) {
//     return '$baseUrl/receipts/$id';
//   }
// }
// ignore_for_file: file_names

class Urls {
  static String ip = "192.168.1.3";
  // static String baseUrl = "http://$ip:8000/api";
  static String baseUrl = "https://super-market-liard.vercel.app/api/api";

  // 🔹 روابط المستخدم
  static String register = '$baseUrl/users/register';
  static String sendveryfi = '$baseUrl/users/emailVerify'; 
  static String resendOtp = '$baseUrl/users/resendOTP';   
  static String login = '$baseUrl/users/login';
  static String forgetPassword = '$baseUrl/users/forgetPassword';
  static String veryfiyForReset = '$baseUrl/users/resetPassword';
  static String profile = '$baseUrl/users/profile';
  static String updateprofile = '$baseUrl/users/update';
  static String logout = '$baseUrl/users/logout';

  // 🔹 روابط الفئات والمنتجات
  static String AddCatogary = '$baseUrl/categories';
  static String fatchCatogary = '$baseUrl/categories';
  static String addClassification = '$baseUrl/classifications';
  static String addProduct = '$baseUrl/AllDetails';
  static String facheClassification = '$baseUrl/classifications';

  // 🔹 روابط المالكين والمدفوعات والفواتير
  static String addOwnar = '$baseUrl/owners';
  static String getOwnar = '$baseUrl/owners';
  static String receipts = '$baseUrl/receipts';
  static String addpayment = '$baseUrl/receiptPayment';
  static String UpdatePayment = '$baseUrl/receiptPayment';
  static String addReceipts = '$baseUrl/ReceiptWithAllDetails';

  // 🔹 روابط الديون
  static String getDiptor = '$baseUrl/debtors';
  static String addDebtors = '$baseUrl/debtors';
  static String addDen = '$baseUrl/WithDebtor';

  // 🔹 روابط الإشعارات
  static String getAllNotifications = '$baseUrl/notifications';
  static String readAllNotifications = '$baseUrl/notifications';
  static String deleteNotifications  = '$baseUrl/delete_notifications';

  // 🔹 روابط عامة
  static getAllProductHome() {
    return '$baseUrl/products';
  }

  // 🔹 الدوال الديناميكية
  static deletCatogary(int id) => '$baseUrl/categories/$id';
  static deletClassification(int id) => '$baseUrl/classifications/$id';
  static deletProduct(int id) => '$baseUrl/products/$id';
  static editCatogary(int id) => '$baseUrl/categories/$id';
  static editClassification(int id) => '$baseUrl/classifications/$id';
  static editProduct(int id) => '$baseUrl/AllDetails/$id';
  static editCenter(int id) => '$baseUrl/owners/$id';
  static deletCenter(int id) => '$baseUrl/owners/$id';
  static deletPayment(int id) => '$baseUrl/receiptPayment/$id';
  static editDen(int id) => '$baseUrl/debts/$id';
  static deleteDen(int id) => '$baseUrl/debts/$id';
  static deleteDebtore(int id) => '$baseUrl/debtors/$id';
  static editDebtore(int id) => '$baseUrl/debtors/$id';
  static editReceipts(int id) => '$baseUrl/receipts/$id';
  static deleteReceipts(int id) => '$baseUrl/receipts/$id';
}
