import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_constants.dart';
import '../../../data/models/client_model.dart';
import '../../../data/models/product_model.dart';
import '../../providers/clients_provider.dart';
import '../../providers/products_provider.dart';
import '../../providers/orders_provider.dart';

class NewOrderScreen extends ConsumerStatefulWidget {
  const NewOrderScreen({super.key});

  @override
  ConsumerState<NewOrderScreen> createState() => _NewOrderScreenState();
}

class _NewOrderScreenState extends ConsumerState<NewOrderScreen> {
  int _currentStep = 0;
  Client? _selectedClient;
  final List<Map<String, dynamic>> _cart = [];
  final _observacionesController = TextEditingController();

  @override
  void dispose() {
    _observacionesController.dispose();
    super.dispose();
  }

  double get _total => _cart.fold(0, (sum, item) => sum + (item['subtotal'] as double));
  int get _totalProducts => _cart.fold(0, (sum, item) => sum + (item['cantidad'] as int));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Nuevo Pedido'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => _showExitDialog(),
        ),
      ),
      body: Column(
        children: [
          // Progress Indicator
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Row(
              children: [
                _StepIndicator(step: 1, label: 'Cliente', isActive: _currentStep >= 0),
                Expanded(child: Container(height: 2, color: _currentStep > 0 ? AppColors.primary : Colors.grey.shade300)),
                _StepIndicator(step: 2, label: 'Productos', isActive: _currentStep >= 1),
                Expanded(child: Container(height: 2, color: _currentStep > 1 ? AppColors.primary : Colors.grey.shade300)),
                _StepIndicator(step: 3, label: 'Resumen', isActive: _currentStep >= 2),
                Expanded(child: Container(height: 2, color: _currentStep > 2 ? AppColors.primary : Colors.grey.shade300)),
                _StepIndicator(step: 4, label: 'Confirmar', isActive: _currentStep >= 3),
              ],
            ),
          ),

          // Content
          Expanded(
            child: _buildStep(),
          ),

          // Bottom Actions
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Row(
              children: [
                if (_currentStep > 0)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => setState(() => _currentStep--),
                      child: const Text('Anterior'),
                    ),
                  ),
                if (_currentStep > 0) const SizedBox(width: 12),
                Expanded(
                  flex: _currentStep > 0 ? 1 : 2,
                  child: ElevatedButton(
                    onPressed: _canProceed() ? _nextStep : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                    ),
                    child: Text(_currentStep == 3 ? 'Confirmar Pedido' : 'Siguiente'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStep() {
    switch (_currentStep) {
      case 0:
        return _buildClientStep();
      case 1:
        return _buildProductsStep();
      case 2:
        return _buildSummaryStep();
      case 3:
        return _buildConfirmStep();
      default:
        return const SizedBox();
    }
  }

  bool _canProceed() {
    switch (_currentStep) {
      case 0:
        return _selectedClient != null;
      case 1:
        return _cart.isNotEmpty;
      case 2:
        return true;
      case 3:
        return true;
      default:
        return false;
    }
  }

  void _nextStep() {
    if (_currentStep == 3) {
      _submitOrder();
    } else {
      setState(() => _currentStep++);
    }
  }

  Widget _buildClientStep() {
    final clients = ref.watch(clientsProvider);

    return clients.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (clientList) {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Selecciona el cliente',
                style: AppTextStyles.headline3,
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: clientList.length,
                itemBuilder: (context, index) {
                  final client = clientList[index];
                  final isSelected = _selectedClient?.id == client.id;
                  return Card(
                    color: isSelected ? AppColors.primary.withOpacity(0.1) : null,
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: isSelected ? AppColors.primary : AppColors.secondary.withOpacity(0.1),
                        child: Icon(
                          Icons.store,
                          color: isSelected ? Colors.white : AppColors.secondary,
                        ),
                      ),
                      title: Text(client.nombre),
                      subtitle: Text(client.direccion),
                      trailing: isSelected ? const Icon(Icons.check_circle, color: AppColors.primary) : null,
                      onTap: () => setState(() => _selectedClient = client),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildProductsStep() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            'Agrega productos al pedido',
            style: AppTextStyles.headline3,
          ),
        ),
        if (_cart.isNotEmpty)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: AppColors.primary.withOpacity(0.1),
            child: Row(
              children: [
                Text('$_totalProducts productos en pedido', style: AppTextStyles.body1),
                const Spacer(),
                Text(
                  'Total: \$${_total.toStringAsFixed(2)}',
                  style: AppTextStyles.headline3.copyWith(color: AppColors.primary),
                ),
              ],
            ),
          ),
        Expanded(
          child: _buildProductsList(),
        ),
      ],
    );
  }

  Widget _buildProductsList() {
    final products = ref.watch(productsProvider);

    return products.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (productList) {
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: productList.length,
          itemBuilder: (context, index) {
            final product = productList[index];
            final cartItem = _cart.firstWhere(
              (item) => item['producto_id'] == product.id,
              orElse: () => {},
            );

            return Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppColors.primary.withOpacity(0.1),
                  child: const Icon(Icons.inventory_2, color: AppColors.primary),
                ),
                title: Text(product.nombre),
                subtitle: Text('SKU: ${product.sku}'),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '\$${product.precio.toStringAsFixed(2)}',
                      style: AppTextStyles.headline3.copyWith(color: AppColors.primary),
                    ),
                    if (cartItem.isNotEmpty)
                      Text(
                        'x${cartItem['cantidad']}',
                        style: AppTextStyles.caption,
                      ),
                  ],
                ),
                onTap: () => _showAddProductDialog(product),
              ),
            );
          },
        );
      },
    );
  }

  void _showAddProductDialog(Product product) {
    int quantity = _cart.firstWhere(
      (item) => item['producto_id'] == product.id,
      orElse: () => {},
    )['cantidad'] ?? 1;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(product.nombre),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('\$${product.precio.toStringAsFixed(2)} c/u'),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    onPressed: quantity > 1
                        ? () => setDialogState(() => quantity--)
                        : null,
                    icon: const Icon(Icons.remove_circle_outline),
                  ),
                  Text(
                    quantity.toString(),
                    style: AppTextStyles.headline2,
                  ),
                  IconButton(
                    onPressed: () => setDialogState(() => quantity++),
                    icon: const Icon(Icons.add_circle_outline),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            if (_cart.any((item) => item['producto_id'] == product.id))
              TextButton(
                onPressed: () {
                  setState(() {
                    _cart.removeWhere((item) => item['producto_id'] == product.id);
                  });
                  Navigator.pop(context);
                },
                child: const Text('Eliminar', style: TextStyle(color: AppColors.error)),
              ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _cart.removeWhere((item) => item['producto_id'] == product.id);
                  _cart.add({
                    'producto_id': product.id,
                    'producto_nombre': product.nombre,
                    'precio': product.precio,
                    'cantidad': quantity,
                    'subtotal': product.precio * quantity,
                  });
                });
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
              child: const Text('Agregar'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Client Info
          Text('Cliente', style: AppTextStyles.headline3),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.store),
              title: Text(_selectedClient!.nombre),
              subtitle: Text(_selectedClient!.direccion),
            ),
          ),
          const SizedBox(height: 16),

          // Products
          Text('Productos', style: AppTextStyles.headline3),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ..._cart.map((item) => ListTile(
                      title: Text(item['producto_nombre'] as String),
                      subtitle: Text(
                        '${item['cantidad']} x \$${(item['precio'] as double).toStringAsFixed(2)}',
                      ),
                      trailing: Text(
                        '\$${(item['subtotal'] as double).toStringAsFixed(2)}',
                        style: AppTextStyles.headline3,
                      ),
                    )),
                const Divider(),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('$_totalProducts productos', style: AppTextStyles.body2),
                          Text('Total', style: AppTextStyles.headline2),
                        ],
                      ),
                      Text(
                        '\$${_total.toStringAsFixed(2)}',
                        style: AppTextStyles.headline1.copyWith(color: AppColors.primary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Observations
          Text('Observaciones (opcional)', style: AppTextStyles.headline3),
          const SizedBox(height: 8),
          TextField(
            controller: _observacionesController,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: 'Agrega alguna observación...',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConfirmStep() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.check_circle,
              size: 100,
              color: AppColors.success,
            ),
            const SizedBox(height: 24),
            Text(
              '¿Confirmar pedido?',
              style: AppTextStyles.headline2,
            ),
            const SizedBox(height: 8),
            Text(
              '${_selectedClient!.nombre}\n$_totalProducts productos - \$${_total.toStringAsFixed(2)}',
              style: AppTextStyles.body1,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submitOrder() async {
    final success = await ref.read(ordersProvider.notifier).createOrder(
          clienteId: _selectedClient!.id,
          clienteNombre: _selectedClient!.nombre,
          detalles: _cart,
          observaciones: _observacionesController.text.trim(),
        );

    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Pedido creado exitosamente'),
            backgroundColor: AppColors.success,
          ),
        );
        context.go('/seller');
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error al crear el pedido'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  void _showExitDialog() {
    if (_cart.isEmpty && _selectedClient == null) {
      context.go('/seller');
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Salir?'),
        content: const Text('Se perderán los datos del pedido.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              context.go('/seller');
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Salir'),
          ),
        ],
      ),
    );
  }
}

class _StepIndicator extends StatelessWidget {
  final int step;
  final String label;
  final bool isActive;

  const _StepIndicator({
    required this.step,
    required this.label,
    required this.isActive,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: isActive ? AppColors.primary : Colors.grey.shade300,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              step.toString(),
              style: TextStyle(
                color: isActive ? Colors.white : Colors.grey,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: isActive ? AppColors.primary : Colors.grey,
          ),
        ),
      ],
    );
  }
}