part of 'product_bloc.dart';

@freezed
class ProductEvent with _$ProductEvent {
  const factory ProductEvent.started() = _Started;
  const factory ProductEvent.getProduct() = _GetProduct;
  const factory ProductEvent.syncProducts() = _SyncProducts;
  const factory ProductEvent.getLocalProduct() = _GetLocalProduct;
}