class WalletState {
  final double balance;
  final String chargeAmount;
  final bool isLoading;
  final bool isTopupLoading;
  final String? topupPaymentUrl;
  final String? error;

  const WalletState({
    required this.balance,
    required this.chargeAmount,
    required this.isLoading,
    required this.isTopupLoading,
    this.topupPaymentUrl,
    this.error,
  });

  factory WalletState.initial() {
    return const WalletState(
      balance: 0.000,
      chargeAmount: '',
      isLoading: false,
      isTopupLoading: false,
    );
  }

  WalletState copyWith({
    double? balance,
    String? chargeAmount,
    bool? isLoading,
    bool? isTopupLoading,
    String? topupPaymentUrl,
    String? error,
    bool clearError = false,
    bool clearTopupPaymentUrl = false,
  }) {
    return WalletState(
      balance: balance ?? this.balance,
      chargeAmount: chargeAmount ?? this.chargeAmount,
      isLoading: isLoading ?? this.isLoading,
      isTopupLoading: isTopupLoading ?? this.isTopupLoading,
      topupPaymentUrl:
          clearTopupPaymentUrl ? null : topupPaymentUrl ?? this.topupPaymentUrl,
      error: clearError ? null : error ?? this.error,
    );
  }
}
