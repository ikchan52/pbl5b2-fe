class ApiEndpoints {
  // 🔥 PUSAT KENDALI IP ADDRESS 🔥
  static const String baseApi = 'https://pardonless-superthoroughly-santo.ngrok-free.dev/api';

  // --- MAPPING DARI SERVER NODE.JS KITA SEKARANG ---
  static const String mesinPing = '$baseApi/mesin/ping';
  static const String mesinAdminRefill = '$baseApi/mesin/admin-refill';
  static const String refillLogs = '$baseApi/mesin/refill-logs'; // Fix path sesuai router IoT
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
  static const String userProfileUpdate = '$baseApi/auth/user/profile/update';
  static const String userPoin = '$baseApi/user/poin';
  static const String poinHistory = '$baseApi/user/riwayat-poin';

  //  TAMBAHAN WAJIB: ENDPOINT ADMIN
  static const String adminDashboard = '$baseApi/admin/dashboard';
  static const String adminMachines = '$baseApi/admin/machines'; // INI YANG BIKIN MESIN LO BISA MUNCUL
  static const String adminUsers = '$baseApi/admin/users';
  static const String adminTransactions = '$baseApi/admin/transactions';
  static const String adminLogs = '$baseApi/admin/logs';
  static const String adminVouchers = '$baseApi/admin/vouchers';
  static const String adminWaterInventory = '$baseApi/admin/water_inventory';

  // PUSAT KENDALI MIDTRANS
  static const String midtransServerKey = 'Mid-server-ocnh8JhAFtRNUv7yhA2dDFHE';
  static const String midtransClientKey = 'Mid-client-WmStnHIvSnJt2Slm';
  
  static const String midtransMerchantBaseUrl = 'https://app.sandbox.midtrans.com/';
  static const String midtransApiBaseUrl = 'https://api.sandbox.midtrans.com/';
}