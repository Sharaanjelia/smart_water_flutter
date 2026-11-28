class XenditInvoiceRequest {
  final String externalId;
  final int amount;
  final String description;
  final String payerEmail;
  final String customerName;
  final String customerPhone;
  final String successRedirectUrl;
  final String failureRedirectUrl;
  final int invoiceDuration;

  XenditInvoiceRequest({
    required this.externalId,
    required this.amount,
    required this.description,
    required this.payerEmail,
    required this.customerName,
    required this.customerPhone,
    this.successRedirectUrl = 'smartwater://payment-return?status=success',
    this.failureRedirectUrl = 'smartwater://payment-return?status=failed',
    this.invoiceDuration = 86400,
  });

  Map<String, dynamic> toJson() {
    return {
      'external_id': externalId,
      'amount': amount,
      'description': description,
      'invoice_duration': invoiceDuration,
      'currency': 'IDR',
      'success_redirect_url': successRedirectUrl,
      'failure_redirect_url': failureRedirectUrl,
      'customer': {
        'given_names': customerName,
        'email': payerEmail,
        'mobile_number': customerPhone,
      },
    };
  }
}

class XenditInvoiceResponse {
  final String id;
  final String externalId;
  final String status;
  final int amount;
  final String invoiceUrl;
  final String expiryDate;

  XenditInvoiceResponse({
    required this.id,
    required this.externalId,
    required this.status,
    required this.amount,
    required this.invoiceUrl,
    required this.expiryDate,
  });

  factory XenditInvoiceResponse.fromJson(Map<String, dynamic> json) {
    return XenditInvoiceResponse(
      id: json['id']?.toString() ?? '',
      externalId: json['external_id']?.toString() ?? '',
      status: json['status']?.toString() ?? 'PENDING',
      amount: (json['amount'] is num) ? (json['amount'] as num).toInt() : 0,
      invoiceUrl: json['invoice_url']?.toString() ?? '',
      expiryDate: json['expiry_date']?.toString() ?? '',
    );
  }
}
