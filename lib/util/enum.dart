// ignore_for_file: constant_identifier_names

enum ProductFormMode { create, edit }

enum UserRole { Admin, Customer, StoreOwner, StableOwner, Advertiser }

extension UserRoleNameX on String? {
  bool get isCustomerRole => this == UserRole.Customer.name;
  bool get isStoreOwnerRole => this == UserRole.StoreOwner.name;
  bool get isStableOwnerRole => this == UserRole.StableOwner.name;
  bool get isAdvertiserRole => this == UserRole.Advertiser.name;
}

enum RequestStatus { initial, loading, success, failure }

enum HomeStatus {
  initial,
  loading,
  auctionsDone,
  productsDone,
  storesDone,
  completed,
}
