import 'dart:io';

import 'package:dukannwalaa/utility/file_handler.dart';
import 'package:htmltopdfwidgets/htmltopdfwidgets.dart';

const htmlText = '''
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Invoice Email Template</title>
    <style>

    </style>
</head>
<body style="font-family: Arial, sans-serif;margin: 0;padding: 0;           background-color: #f4f4f4;">

    <div class="container" style="max-width: 800px;margin: 20px auto;       background-color: #fff;padding: 20px;box-shadow: 0 0 10px rgba(0,0,0,0.1);">
        <h2 style=" text-align: center;color: #333;">Tax Invoice</h2>
        
        <div class="highlight">
            <strong>Sold By:</strong> Body Cupid Private Limited.<br>
            Ship From: Address, etc.<br>
            GSTIN: 19AACGB5751N1Z5<br>
            PAN: AAGCB5751N
        </div>

        <table style="width: 100%;border-collapse: collapse;          margin-top: 20px;    border: 1px solid #ddd;padding: 8px;">
            <tr>
                <td><strong>Order ID:</strong> OD431287015624601100</td>
                <td><strong>Invoice Number:</strong> FAJINZ5200646336</td>
            </tr>
            <tr>
                <td><strong>Bill To:</strong> Abhishek<br>House no. 56, Kungi gali gausarganj...<br>Phone: xxxxxxxx</td>
                <td><strong>Ship To:</strong> Abhishek<br>House no. 56, Kungi gali gausarganj...<br>Phone: xxxxxxxx</td>
            </tr>
            <tr>
                <td><strong>Invoice Date:</strong> 18-05-2024</td>
                <td><strong>Order Date:</strong> 18-05-2024</td>
            </tr>
        </table>

          <table style="width: 100%;border-collapse: collapse;          margin-top: 20px;    border: 1px solid #ddd;padding: 8px;">
            <thead>
                <tr>
                    <th>Title</th>
                    <th>Qty</th>
                    <th>Gross Amount ₹</th>
                    <th>Discount ₹</th>
                    <th>Taxable Value ₹</th>
                    <th>IGST ₹</th>
                    <th>Total ₹</th>
                </tr>
            </thead>
            <tbody>
                <tr>
                    <td>WOW SKIN SCIENCE Onion Hair Oil</td>
                    <td>1</td>
                    <td>299.00</td>
                    <td>-60.00</td>
                    <td>202.55</td>
                    <td>36.45</td>
                    <td>239.00</td>
                </tr>
                <tr>
                    <td>Shipping And Handling Charges</td>
                    <td>1</td>
                    <td>40.00</td>
                    <td>-40.00</td>
                    <td>0.00</td>
                    <td>0.00</td>
                    <td>0.00</td>
                </tr>
            </tbody>
            <tfoot>
                <tr>
                    <td colspan="6" class="total">Grand Total</td>
                    <td class="total">₹ 239.00</td>
                </tr>
            </tfoot>
        </table>

        <div class="footer" style="margin-top: 20px;font-size: 12px;color: #888;text-align: center;">
            Returns Policy: Returns allowed with original packaging and invoice.<br>
            Contact Flipkart: 1800 208 9898 | www.flipkart.com/helpcentre
        </div>
    </div>

</body>
</html>

  ''';

Future<File> createDocument() async {
  final newpdf = Document();
  final List<Widget> widgets = await HTMLToPdf().convert(
    htmlText,
  );

  newpdf.addPage(MultiPage(
      maxPages: 200,
      build: (context) {
        return widgets;
      }));
  return FileHandler.saveDocument(name: 'my_invoice.pdf', data: newpdf);
}
