import 'package:crude_app/controller/controller.dart';
import 'package:crude_app/model/product.dart';
import 'package:flutter/material.dart';

class Crud extends StatefulWidget {
  const Crud({super.key});

  @override
  State<Crud> createState() => _CrudState();
}

class _CrudState extends State<Crud> {
  ProductController productController = ProductController();
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  Future fetchData() async {
    setState(() {
      isLoading = true;
    });

    try {
      await productController.getProduct();
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  void productDialog(bool isUpdate, {Data? data}) {
    TextEditingController productNameController = TextEditingController();
    TextEditingController productIMGController = TextEditingController();
    TextEditingController productQTYController = TextEditingController();
    TextEditingController productUnitPriceController = TextEditingController();
    //TextEditingController productTotalPriceController = TextEditingController();

    if (isUpdate) {
      productNameController.text = data!.productName.toString();
      productIMGController.text = data.img.toString();
      productQTYController.text = data.qty.toString();
      productUnitPriceController.text = data.unitPrice.toString();
      //productTotalPriceController.text = data.totalPrice.toString();
    }

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isUpdate ? 'Edit product' : 'Add product'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: productNameController,
              keyboardType: TextInputType.text,
              enableInteractiveSelection: true,
              contextMenuBuilder:
                  (BuildContext context, EditableTextState editableTextState) {
                    return AdaptiveTextSelectionToolbar.editableText(
                      editableTextState: editableTextState,
                    );
                  },
              decoration: InputDecoration(
                labelText: 'Name',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 5),
            TextField(
              controller: productIMGController,
              enableInteractiveSelection: true,
              keyboardType: TextInputType.text,
              contextMenuBuilder:
                  (BuildContext context, EditableTextState editableTextState) {
                    return AdaptiveTextSelectionToolbar.editableText(
                      editableTextState: editableTextState,
                    );
                  },

              decoration: InputDecoration(
                labelText: 'Image',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 5),
            TextField(
              controller: productQTYController,
              keyboardType: TextInputType.number,
              enableInteractiveSelection: true,
              contextMenuBuilder:
                  (BuildContext context, EditableTextState editableTextState) {
                    return AdaptiveTextSelectionToolbar.editableText(
                      editableTextState: editableTextState,
                    );
                  },
              decoration: InputDecoration(
                labelText: 'QTY',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 5),
            TextField(
              controller: productUnitPriceController,
              keyboardType: TextInputType.number,
              enableInteractiveSelection: true,
              contextMenuBuilder:
                  (BuildContext context, EditableTextState editableTextState) {
                    return AdaptiveTextSelectionToolbar.editableText(
                      editableTextState: editableTextState,
                    );
                  },
              decoration: InputDecoration(
                labelText: 'Unite price',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 5),

            SizedBox(height: 5),
          ],
        ),

        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
            },
            child: Text('Cancel'),
          ),

          TextButton(
            onPressed: () async {
              if (isUpdate) {
                productController.updateProduct(
                  Data(
                    productName: productNameController.text,
                    img: productIMGController.text,
                    qty: int.parse(productQTYController.text),
                    unitPrice: int.parse(productUnitPriceController.text),
                  ),
                  data!.sId.toString(),
                );

                await fetchData();
              } else {
                await productController.createProduct(
                  Data(
                    productName: productNameController.text,
                    img: productIMGController.text,
                    qty: int.parse(productQTYController.text),
                    unitPrice: int.parse(productUnitPriceController.text),
                  ),
                );
              }

              await fetchData();
              if (mounted) {
                Navigator.pop(context);
              }
            },
            child: Text('Submit'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('My Products'),
        backgroundColor: const Color.fromARGB(255, 44, 206, 192),
        actions: [
          IconButton(onPressed: () {}, icon: Icon(Icons.search)),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: IconButton(
              onPressed: () {},
              icon: Icon(Icons.shopping_cart),
            ),
          ),
        ],
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : GridView.builder(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                childAspectRatio: 0.68,
              ),
              itemCount: productController.products.length,
              itemBuilder: (context, index) {
                final product = productController.products[index];

                return Card(
                  child: Column(
                    children: [
                      SizedBox(
                        height: 190,
                        child: Stack(
                          children: [
                            Image.network(product.img.toString(), width: 250),
                            Positioned(
                              top: 0,
                              right: 0,
                              child: IconButton(
                                onPressed: () {},
                                icon: Icon(Icons.add_shopping_cart),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        textAlign: TextAlign.center,
                        product.productName.toString(),
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 5),
                          child: Row(
                            children: [
                              Text('Stock: ${product.qty}'),
                              Spacer(),
                              Text('Unit Price: ${product.unitPrice}'),
                            ],
                          ),
                        ),
                      ),

                      Expanded(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            IconButton(
                              onPressed: () {
                                productDialog(true, data: product);
                              },
                              icon: Icon(Icons.edit_note, color: Colors.blue),
                            ),
                            IconButton(
                              onPressed: () async {
                                final shouldDelete = await showDialog<bool>(
                                  context: context,
                                  builder: (dialogContext) => AlertDialog(
                                    title: Text('Delete product?'),
                                    content: Text(
                                      'Are you sure you want to delete this product?',
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () {
                                          Navigator.pop(dialogContext, false);
                                        },
                                        child: Text('Cancel'),
                                      ),
                                      TextButton(
                                        onPressed: () {
                                          Navigator.pop(dialogContext, true);
                                        },
                                        child: Text('OK'),
                                      ),
                                    ],
                                  ),
                                );

                                if (shouldDelete != true || !context.mounted) {
                                  return;
                                }

                                final deleted = await productController
                                    .deleteProduct(product.sId.toString());
                                if (!context.mounted) {
                                  return;
                                }

                                if (deleted) {
                                  await fetchData();
                                  if (!context.mounted) {
                                    return;
                                  }

                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Product Deleted...!'),
                                    ),
                                  );
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('something wrong...!'),
                                    ),
                                  );
                                }
                              },
                              icon: Icon(Icons.delete, color: Colors.red),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 20),
                    ],
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color.fromARGB(255, 57, 224, 213),
        onPressed: () {
          productDialog(false);
        },
        child: Icon(Icons.add),
      ),
    );
  }
}
