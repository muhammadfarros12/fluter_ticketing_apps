import 'package:bloc/bloc.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:ticketing_apps/data/local_datasources/product_local_datasource.dart';
import 'package:ticketing_apps/data/remote_datasources/product_remote_datasource.dart';
import 'package:ticketing_apps/models/responses/product_response_model.dart';

part 'product_bloc.freezed.dart';
part 'product_event.dart';
part 'product_state.dart';
// import 'package:connectivity_plus/connectivity_plus.dart';

class ProductBloc extends Bloc<ProductEvent, ProductState> {
  final ProductRemoteDatasource productRemoteDatasource;
  final ProductLocalDatasource productLocalDatasource;
  ProductBloc(this.productRemoteDatasource, this.productLocalDatasource)
    : super(_Initial()) {
    List<Product> product = [];
    on<_GetProduct>((event, emit) async {
      emit(_Loading());
      final response = await productRemoteDatasource.getProduct();

      response.fold(
        (error) {
          emit(_Error(error));
        },
        (data) {
          emit(_Success(data.data ?? []));
        },
      );
    });
    on<_SyncProducts>((event, emit)  async {
      final List<ConnectivityResult> connectivityResult = await (Connectivity().checkConnectivity());
      if (connectivityResult.contains(ConnectivityResult.none)) {
        emit(_Error('No internet connection'));
      } else {
        emit(_Loading());
        final response = await productRemoteDatasource.getProduct();
        productLocalDatasource.removeAllProduct();
        productLocalDatasource.insertAllProduct(response.getOrElse(() => ProductResponseModel(data: [])).data ?? []);

        product = response.getOrElse(() => ProductResponseModel(data: [])).data ?? [];

        emit(_Success(product));
      }
    });
    on<_GetLocalProduct>((event, emit) async {
      emit(_Loading());
      final localData = await productLocalDatasource.getProduct();
      product = localData;
      emit(_Success(localData));
    });
  }
}
