class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final Map<String, dynamic>? errors;

  ApiException({
    required this.message,
    this.statusCode,
    this.errors,
  });

  @override
  String toString() => message;

  factory ApiException.fromStatusCode(
    int statusCode, {
    String? serverMessage,
    Map<String, dynamic>? errors,
  }) {
    String cleanMessage = serverMessage ?? '';

    switch (statusCode) {
      case 400:
        return ApiException(
          message: cleanMessage.isNotEmpty
              ? cleanMessage
              : 'Permintaan tidak valid. Silakan periksa kembali data Anda.',
          statusCode: statusCode,
          errors: errors,
        );
      case 401:
        return ApiException(
          message: cleanMessage.isNotEmpty && !cleanMessage.contains('Unauthenticated')
              ? cleanMessage
              : 'Kombinasi identitas dan kata sandi salah atau sesi telah kedaluwarsa.',
          statusCode: statusCode,
          errors: errors,
        );
      case 403:
        return ApiException(
          message: cleanMessage.isNotEmpty
              ? cleanMessage
              : 'Akses ditolak: Anda tidak memiliki wewenang untuk tindakan ini.',
          statusCode: statusCode,
          errors: errors,
        );
      case 404:
        return ApiException(
          message: cleanMessage.isNotEmpty
              ? cleanMessage
              : 'Layanan atau data yang diminta tidak ditemukan.',
          statusCode: statusCode,
          errors: errors,
        );
      case 422:
        String validationMsg = 'Data yang dikirimkan belum lengkap atau tidak valid.';
        if (errors != null && errors.isNotEmpty) {
          final firstVal = errors.values.first;
          if (firstVal is List && firstVal.isNotEmpty) {
            validationMsg = firstVal.first.toString();
          } else if (firstVal is String) {
            validationMsg = firstVal;
          }
        } else if (cleanMessage.isNotEmpty) {
          validationMsg = cleanMessage;
        }
        return ApiException(
          message: validationMsg,
          statusCode: statusCode,
          errors: errors,
        );
      case 500:
      case 502:
      case 503:
        return ApiException(
          message: 'Terjadi gangguan pada server pusat. Silakan coba beberapa saat lagi.',
          statusCode: statusCode,
          errors: errors,
        );
      default:
        return ApiException(
          message: cleanMessage.isNotEmpty
              ? cleanMessage
              : 'Terjadi kesalahan komunikasi ($statusCode). Silakan coba lagi.',
          statusCode: statusCode,
          errors: errors,
        );
    }
  }

  factory ApiException.connectionError() {
    return ApiException(
      message: 'Tidak dapat terhubung ke server Smart Water. Pastikan server aktif dan periksa koneksi internet Anda.',
    );
  }

  factory ApiException.timeout() {
    return ApiException(
      message: 'Koneksi ke server melebihi batas waktu (timeout). Silakan periksa koneksi Anda.',
    );
  }
}
