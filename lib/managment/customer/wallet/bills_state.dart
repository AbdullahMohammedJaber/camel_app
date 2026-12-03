class BillLineItem {
  final String productName;
  final double price;

  const BillLineItem({required this.productName, required this.price});

  factory BillLineItem.fromJson(Map<dynamic, dynamic> json) {
    return BillLineItem(
      productName:
          (json['productName'] ?? json['name'] ?? json['title'] ?? '')
              .toString(),
      price: _toDouble(json['price'] ?? json['amount']) ?? 0,
    );
  }
}

class BillModel {
  final String invoiceNumber;
  final String date;
  final double total;
  final List<BillLineItem> items;

  const BillModel({
    required this.invoiceNumber,
    required this.date,
    required this.total,
    required this.items,
  });

  factory BillModel.fromJson(Map<dynamic, dynamic> json) {
    final rawItems = json['items'] ?? json['products'] ?? json['details'];
    final items =
        rawItems is List
            ? rawItems
                .whereType<Map>()
                .map((item) => BillLineItem.fromJson(item))
                .toList()
            : <BillLineItem>[];

    return BillModel(
      invoiceNumber:
          (json['invoiceNumber'] ??
                  json['transactionNumber'] ??
                  json['referenceNumber'] ??
                  json['id'] ??
                  '')
              .toString(),
      date: _formatDate(
        json['date'] ?? json['createdAt'] ?? json['created_On'],
      ),
      total: _toDouble(json['total'] ?? json['amount'] ?? json['value']) ?? 0,
      items: items,
    );
  }
}

class BillsState {
  final bool isLoading;
  final List<BillModel> bills;
  final String? error;

  const BillsState({required this.isLoading, required this.bills, this.error});

  factory BillsState.initial() {
    return const BillsState(isLoading: true, bills: []);
  }

  BillsState copyWith({
    bool? isLoading,
    List<BillModel>? bills,
    String? error,
    bool clearError = false,
  }) {
    return BillsState(
      isLoading: isLoading ?? this.isLoading,
      bills: bills ?? this.bills,
      error: clearError ? null : error ?? this.error,
    );
  }
}

double? _toDouble(dynamic value) {
  if (value is double) return value;
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '');
}

String _formatDate(dynamic value) {
  final date = DateTime.tryParse(value?.toString() ?? '');
  if (date == null) return value?.toString() ?? '';
  return '${date.day}/${date.month}/${date.year}';
}
