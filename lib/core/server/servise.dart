bool testMode = false;

class ApiService {
  ApiService._();
  static String url = 'https://api.camel.market';
  static String domain =
      testMode
          ? "https://api.camel.market/api/"
          : "https://api.camel.market/api/";
  static String login = "Auth/Login";
  static String signup = "Auth/Register";
  static String updateVerificationFiles = "Auth/UpdateVerificationFiles";
  static String getMyVerificationData = "Auth/GetMyVerificationData";
  static String submitVerification = "Auth/SubmitVerification";
  static String logout = "Auth/Logout";
  static String refreshToken = "Auth/RefreshToken";
  static String getCountries = "Auth/GetCountries";
  static String deleteMyAccount = "Auth/DeleteMyAccount";
  static String vOtp = "Auth/VerifyOtp";
  static String resendCode = "Auth/ResendOtp";
  static String forgotPassword = "Auth/ForgotPassword";
  static String resetPassword = "Auth/ResetPassword";
  static String getMyPlan = "Subscription/GetMyPlan";
  static String getCurrentSubscription = "Subscription/GetCurrentSubscription";
  static String createSubscriptionPayment =
      "Payments/CreateSubscriptionPayment";
  static String createWalletTopupPayment = "Payments/CreateWalletTopupPayment";
  static String checkPaymentStatusTester = "Payments/CheckPaymentStatusTester";
  static String getFeaturePlans = "FeaturePlansManagement/GetPlans";
  static String purchaseProductPackage = "ProductPackages/PurchasePackage";
  static String getMyPackages = "ProductPackages/GetMyPackages";
  static String getMyActivePackages = "ProductPackages/GetMyActivePackages";
  static String auctions = "Auctions/GetAuctions";
  static String auctionsDetails = "Auctions/GetById";
  static String placeBid = "Auctions/PlaceBid";
  static String allShops = "Users/GetStores";
  static String products = "Products/GetProducts";
  static String randomAd = "Ads/GetRandomAd";
  static String addProduct = "Products/Create";
  static String addAuction = "Auctions/Create";
  static String updateProduct = "Products/Update";
  static String sellerDetails = "Users/GetMyBusinessProfile";
  static String businessProfileDetails = "Users/GetBusinessProfileDetails";
  static String updateBusinessProfile = "Users/UpdateMyBusinessProfile";
  static String customerProfile = "Users/GetMyCustomerProfile";
  static String updateMyProfile = "Users/UpdateMyProfile";
  static String myProduct = "Products/GetMyProducts";
  static String deleteProduct = "Products/Delete";
  static String detailsProduct = "Products/GetProductById";
  static String category = "Categories/GetAll";
  static String openingClosingCategories =
      "Categories/GetCategoriesOpeningClosing";
  static String breeds = "Breeds/GetAll";
  static String conversation = "Chat/GetConversations";
  static String myAuction = "Auctions/GetMyAuctions";
  static String startLive = "LiveStreams/Start";
  static String endLive = "LiveStreams/End";
  static String getToken = "LiveStreams/GetToken";
  static String getLives = "LiveStreams/GetLives";
  static String getMyLives = "LiveStreams/GetMyLives";
  static String reportLive = "LiveRepots/AddRepotLive";
  static String startChat = "Chat/Start";
  static String sendMessage = "Chat/Send";
  static String getMessages = "Chat/GetMessages";
  static String notifications = "Notifications/Get";
  static String saveNotificationToken = "Notifications/SaveToken";
  static String markNotificationAsRead = "Notifications/MarkAsRead";
  static String createComplaint = "Complaints/Create";
  static String getMyWallet = "Wallets/GetMyWallet";
  static String getMyTransaction = "Wallets/GetMyTransaction";
  static String privacyPolicy = "Admin/GetPrivacyPolicy";
  static String termsAndConditions = "Admin/GetTermsAndConditions";
}
