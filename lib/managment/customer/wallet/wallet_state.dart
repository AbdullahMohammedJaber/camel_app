enum WalletPaymentMethod { card, kNet }

class WalletState {
  final double balance;
  final String walletAddress;
  final String chargeAmount;
  final WalletPaymentMethod selectedPaymentMethod;
  final bool isLoading;
  final bool isTopupLoading;
  final String? topupPaymentUrl;
  final String? error;

  const WalletState({
    required this.balance,
    required this.walletAddress,
    required this.chargeAmount,
    required this.selectedPaymentMethod,
    required this.isLoading,
    required this.isTopupLoading,
    this.topupPaymentUrl,
    this.error,
  });

  factory WalletState.initial() {
    return const WalletState(
      balance: 0.000,
      walletAddress: '123655255-abe',
      chargeAmount: '',
      selectedPaymentMethod: WalletPaymentMethod.kNet,
      isLoading: false,
      isTopupLoading: false,
    );
  }

  WalletState copyWith({
    double? balance,
    String? walletAddress,
    String? chargeAmount,
    WalletPaymentMethod? selectedPaymentMethod,
    bool? isLoading,
    bool? isTopupLoading,
    String? topupPaymentUrl,
    String? error,
    bool clearError = false,
    bool clearTopupPaymentUrl = false,
  }) {
    return WalletState(
      balance: balance ?? this.balance,
      walletAddress: walletAddress ?? this.walletAddress,
      chargeAmount: chargeAmount ?? this.chargeAmount,
      selectedPaymentMethod:
          selectedPaymentMethod ?? this.selectedPaymentMethod,
      isLoading: isLoading ?? this.isLoading,
      isTopupLoading: isTopupLoading ?? this.isTopupLoading,
      topupPaymentUrl:
          clearTopupPaymentUrl ? null : topupPaymentUrl ?? this.topupPaymentUrl,
      error: clearError ? null : error ?? this.error,
    );
  }
}
