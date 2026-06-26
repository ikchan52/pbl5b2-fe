class ApiEndpoints {
  // 🔥 PUSAT KENDALI IP ADDRESS 🔥
  static const String baseApi = 'http://api.watercharger.my.id/api';

  // --- MAPPING DARI SERVER NODE.JS KITA SEKARANG ---
  static const String mesinPing = '$baseApi/mesin/ping';
  static const String mesinAdminRefill = '$baseApi/mesin/admin-refill';
  static const String refillLogs = '$baseApi/refill-logs';
  static const String checkVoucherMesin = '$baseApi/mesin/check-voucher';
  
  // Endpoint Auth
  static const String login = '$baseApi/auth/login';
  static const String register = '$baseApi/auth/register';
  static const String loginGoogle = '$baseApi/auth/login-google';
  
  // Endpoint Transaksi 
  static const String transaksiSimpan = '$baseApi/transaksi/simpan';
  static const String transaksiList = '$baseApi/transaksi';
  
  // Endpoint User Features
  static const String userDashboard = '$baseApi/user/dashboard';
  static const String userHistory = '$baseApi/user/history'; 
  static const String userProfileUpdate = '$baseApi/user/profile/update';

  // 🔥 PUSAT KENDALI MIDTRANS 🔥
  // Nanti kalau pindah ke Production, tinggal ganti key & hapus tulisan 'sandbox' di URL
  static const String midtransServerKey = 'Mid-server-ocnh8JhAFtRNUv7yhA2dDFHE';
  static const String midtransClientKey = 'Mid-client-WmStnHIvSnJt2Slm';
  
  static const String midtransMerchantBaseUrl = 'https://app.sandbox.midtrans.com/';
  static const String midtransApiBaseUrl = 'https://api.sandbox.midtrans.com/';
}