import 'dart:io';

String? readLine(String label) {
  stdout.write(label);
  return stdin.readLineSync()?.trim();
}

int? readWholeNumber(String label) {
  final text = readLine(label);
  return text == null ? null : int.tryParse(text);
}

double? readDecimal(String label) {
  final text = readLine(label);
  return text == null ? null : double.tryParse(text);
}

String pesos(num value) => 'PHP ${value.toStringAsFixed(2)}';

double roundCentavos(double value) => (value * 100).round() / 100;

void showMenu() {
  print('Product menu');
  print('101 Keyboard         PHP 850.00');
  print('102 Mouse            PHP 450.00');
  print('103 USB Flash Drive  PHP 650.00');
  print('104 Headset          PHP 1,200.00');
  print('105 Webcam           PHP 1,500.00');
  print('0 Finish order');
}

void main() {
  print('ABC RETAIL STORE');

  var transactionNumber = 0;
  var completedTransactions = 0;
  var sessionItems = 0;
  var sessionGross = 0.0;
  var sessionDiscount = 0.0;
  var sessionTax = 0.0;
  var sessionSales = 0.0;
  var highestSale = 0.0;

  String customer;
  bool anotherCustomer;

  do {
    while (true) {
      final input = readLine('Customer name: ') ?? '';
      if (input.trim().isNotEmpty) {
        customer = input.trim();
        break;
      }
      print('Customer name cannot be empty.');
    }

    String membership;
    while (true) {
      final input = (readLine('Membership (Y/N): ') ?? '').toUpperCase();
      if (input == 'Y' || input == 'N') {
        membership = input;
        break;
      }
      print('Please enter Y or N.');
    }

    print('Customer: $customer');
    showMenu();

    var totalItems = 0;
    var grossAmount = 0.0;

    while (true) {
      final code = readWholeNumber('Product code (0 to finish): ');

      if (code == null) {
        print('Invalid product code.');
        continue;
      }
      if (code == 0) {
        break;
      }

      double? unitPrice;
      String? productName;

      switch (code) {
        case 101:
          unitPrice = 850.00;
          productName = 'Keyboard';
          break;
        case 102:
          unitPrice = 450.00;
          productName = 'Mouse';
          break;
        case 103:
          unitPrice = 650.00;
          productName = 'USB Flash Drive';
          break;
        case 104:
          unitPrice = 1200.00;
          productName = 'Headset';
          break;
        case 105:
          unitPrice = 1500.00;
          productName = 'Webcam';
          break;
        default:
          print('Invalid product code.');
      }

      if (unitPrice == null || productName == null) {
        continue;
      }

      int quantity;
      while (true) {
        final input = readWholeNumber('Quantity for $productName: ');
        if (input != null && input > 0) {
          quantity = input;
          break;
        }
        print('Quantity must be a positive whole number.');
      }

      final subtotal = unitPrice * quantity;
      totalItems += quantity;
      grossAmount += subtotal;
      print('Added $quantity x $productName (${pesos(subtotal)}).');
    }

    if (totalItems == 0) {
      print('Order cancelled: no products selected.');
    } else {
      double discountRate;
      if (membership == 'Y') {
        if (grossAmount < 2000) {
          discountRate = 0.03;
        } else if (grossAmount < 5000) {
          discountRate = 0.08;
        } else if (grossAmount < 10000) {
          discountRate = 0.13;
        } else {
          discountRate = 0.18;
        }
      } else {
        if (grossAmount < 2000) {
          discountRate = 0.00;
        } else if (grossAmount < 5000) {
          discountRate = 0.05;
        } else if (grossAmount < 10000) {
          discountRate = 0.10;
        } else {
          discountRate = 0.15;
        }
      }

      final discountAmount = roundCentavos(grossAmount * discountRate);
      final netSubtotal = roundCentavos(grossAmount - discountAmount);
      final taxAmount = roundCentavos(netSubtotal * 0.12);
      final amountDue = roundCentavos(netSubtotal + taxAmount);

      double? cashPayment;
      while (true) {
        final paymentText = readLine('Cash payment: ');
        if (paymentText == null) {
          print('Payment cancelled: no payment was entered.');
          cashPayment = null;
          break;
        }

        final input = double.tryParse(paymentText);
        if (input == null || !input.isFinite) {
          print('Payment must be a finite number.');
          continue;
        }
        if (input < amountDue) {
          print('Insufficient payment. Amount due is ${pesos(amountDue)}.');
          continue;
        }
        cashPayment = roundCentavos(input);
        break;
      }

      if (cashPayment == null) {
        // Cancel this checkout without recording a paid sale.
      } else {
        final change = roundCentavos(cashPayment - amountDue);
        transactionNumber += 1;
        completedTransactions += 1;
        sessionItems += totalItems;
        sessionGross = roundCentavos(sessionGross + grossAmount);
        sessionDiscount = roundCentavos(sessionDiscount + discountAmount);
        sessionTax = roundCentavos(sessionTax + taxAmount);
        sessionSales = roundCentavos(sessionSales + amountDue);
        if (amountDue > highestSale) {
          highestSale = amountDue;
        }

        print('============================================');
        print('           ABC RETAIL STORE');
        print('            CUSTOMER RECEIPT');
        print('============================================');
        print(
          'Transaction No. : ${transactionNumber.toString().padLeft(4, '0')}',
        );
        print('Customer        : $customer');
        print('Membership      : ${membership == 'Y' ? 'Member' : 'Regular'}');
        print('--------------------------------------------');
        print('Total Items     : $totalItems');
        print('Gross Amount    : ${pesos(grossAmount)}');
        print(
          'Discount (${(discountRate * 100).round()}%)  : ${pesos(discountAmount)}',
        );
        print('Net Subtotal    : ${pesos(netSubtotal)}');
        print('Sales Tax (12%) : ${pesos(taxAmount)}');
        print('--------------------------------------------');
        print('TOTAL PAYABLE   : ${pesos(amountDue)}');
        print('Cash Payment    : ${pesos(cashPayment)}');
        print('CHANGE          : ${pesos(change)}');
        print('============================================');
        print('          Thank you for shopping!');
        print('============================================');
      }
    }

    while (true) {
      final inputText = readLine('Process another customer? (Y/N): ');
      if (inputText == null) {
        anotherCustomer = false;
        break;
      }
      final input = inputText.toUpperCase();
      if (input == 'Y') {
        anotherCustomer = true;
        break;
      }
      if (input == 'N') {
        anotherCustomer = false;
        break;
      }
      print('Please enter Y or N.');
    }
  } while (anotherCustomer);

  final averageSale = completedTransactions == 0
      ? 0.0
      : roundCentavos(sessionSales / completedTransactions);

  print('============================================');
  print('          END-OF-SESSION SALES REPORT');
  print('============================================');
  print('Total Transactions : $completedTransactions');
  print('Total Items Sold   : $sessionItems');
  print('Gross Sales        : ${pesos(sessionGross)}');
  print('Total Discounts    : ${pesos(sessionDiscount)}');
  print('Total Sales Tax    : ${pesos(sessionTax)}');
  print('Total Sales        : ${pesos(sessionSales)}');
  print('Average Sale       : ${pesos(averageSale)}');
  print('Highest Sale       : ${pesos(highestSale)}');
  print('============================================');
}
