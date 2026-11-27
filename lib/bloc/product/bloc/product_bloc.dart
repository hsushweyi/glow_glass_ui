import 'package:bloc/bloc.dart';
import 'package:glow_glass/model/product_model.dart';
import 'package:glow_glass/repo/product_repo.dart';
import 'package:meta/meta.dart';

part 'product_event.dart';
part 'product_state.dart';

class ProductBloc extends Bloc<ProductEvent, ProductState> {
  final Repository productRepository;
  ProductBloc(this.productRepository) : super(ProductInitial()) {
    on<LoadProducts>(_onLoadProducts);
  }
  _onLoadProducts(LoadProducts event, Emitter<ProductState> emit) async {
    emit(ProductLoading());
    try {
      // Simulate a delay for loading products
      await Future.delayed(Duration(seconds: 2));
      // Here you would typically fetch products from a repository or API
      final products = await productRepository.getItems();
      emit(ProductLoaded(products: products));
    } catch (e) {
      emit(ProductError(e.toString()));
    }
  }
}
