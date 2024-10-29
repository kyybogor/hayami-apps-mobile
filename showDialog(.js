showDialog(
                              context: context,
                              builder: (_) => new AlertDialog(
                                title: Text("Detail SKU"),
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                  BorderRadius.all(
                                    Radius.circular(10.0))),
                                content: Builder(
                                  builder: (context) {
                                    // Get available height and width of the build area of this widget. Make a choice depending on the size.                              
                                    var height = MediaQuery.of(context).size.height;
                                    var width = MediaQuery.of(context).size.width;

                                    return Container(
                                      key: formKey,
                                      child: ListView(
                                        children: [
                                          TextFormField (  
                                              // controller: controllerSku,
                                              decoration: InputDecoration(  
                                                border: OutlineInputBorder(
                                                  borderRadius: BorderRadius.all(Radius.circular(10.0)),
                                                ),
                                                labelText: 'SKU',  
                                                hintText: 'Enter SKU',  
                                              ),
                                              keyboardType: TextInputType.multiline,
                                              maxLines: null,  
                                              initialValue: list[index]['sku']
                                            ),
                                            const SizedBox(height: 10.0),
                                            TextFormField (  
                                              // controller: suggestion,
                                              decoration: InputDecoration(  
                                                border: OutlineInputBorder(
                                                  borderRadius: BorderRadius.all(Radius.circular(10.0)),
                                                ),
                                                labelText: 'Suggestion',  
                                                hintText: 'Enter Suggestion',  
                                              ),
                                              keyboardType: TextInputType.multiline,
                                              maxLines: null,  
                                              initialValue: ""
                                            ),
                                            const SizedBox(height: 10.0),
                                            TextFormField (  
                                              // controller: barcode_barang,
                                              decoration: InputDecoration(  
                                                border: OutlineInputBorder(
                                                  borderRadius: BorderRadius.all(Radius.circular(10.0)),
                                                ),
                                                labelText: 'Barcode Barang',  
                                                hintText: 'Enter Barcode Barang',  
                                              ),
                                              keyboardType: TextInputType.multiline,
                                              maxLines: null,  
                                              initialValue: ""
                                            ),
                                            const SizedBox(height: 10.0),
                                            TextFormField (  
                                              // controller: barcode_rak,
                                              decoration: InputDecoration(  
                                                border: OutlineInputBorder(
                                                  borderRadius: BorderRadius.all(Radius.circular(10.0)),
                                                ),
                                                labelText: 'Barcode Rak',  
                                                hintText: 'Enter Barcode Rak',  
                                              ),
                                              keyboardType: TextInputType.multiline,
                                              maxLines: null,  
                                              // initialValue: "",
                                              validator: (value) {
                                                if (value!.isEmpty){
                                                  return 'Barcode Rak tidak boleh kosong!';
                                                }
                                              },
                                            ),
                                            const SizedBox(height: 20.0),
                                            ElevatedButton(
                                              child: Text('Update', style: TextStyle(color: Colors.white)),
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: Colors.blue,
                                              // primary: Colors.green,
                                            ),
                                              // style: OutlinedButton.styleFrom(minimumSize: const Size(200, 50)),
                                              onPressed: () {

                                                // if(formKey.currentState!.validate(){
                                                  // _ubah();
                                                  // _ubah().then(value){
                                                  //   if(value){
                                                      final snackBar = SnackBar(
                                                        content: const Text('Data berhasil diupdate!'),
                                                      );
                                                      ScaffoldMessenger.of(context).showSnackBar(snackBar);
                                                    // }
                                                  // }
                                                // });

                                                
                                                Navigator.pop(context);
                                              },
                                              // child: Text(
                                              //   "Save".toUpperCase(),
                                              //   style: const TextStyle(
                                              //       fontWeight: FontWeight.bold, color: Colors.blue),
                                              // ),
                                            )
                                        ]
                                      ),
                                      height: 340,
                                      width: width,
                                    );
                                  },
                                ),
                              )
                            );