// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appTitle => 'Flutter Blueprint';

  @override
  String get commonRetry => 'Coba Lagi';

  @override
  String get commonClose => 'Tutup';

  @override
  String get commonSave => 'Simpan';

  @override
  String get commonReset => 'Reset';

  @override
  String get commonSearchHint => 'Cari...';

  @override
  String get commonSearchEmpty => 'Tidak ada hasil yang cocok';

  @override
  String get commonLoadingMessage => 'Mohon tunggu...';

  @override
  String get paginationLoadingMore => 'Memuat data lainnya...';

  @override
  String get paginationLoadMoreFailed =>
      'Gagal memuat data lainnya. Silakan coba lagi.';

  @override
  String get paginationEndOfList => 'Semua data sudah ditampilkan';

  @override
  String appVersionLabel({
    required String appName,
    required String version,
    required String buildNumber,
  }) {
    return '$appName v$version ($buildNumber)';
  }

  @override
  String appVersionLabelWithFlavor({
    required String appName,
    required String version,
    required String buildNumber,
    required String flavor,
  }) {
    return '$appName v$version ($buildNumber) · $flavor';
  }

  @override
  String get exitAppTitle => 'Keluar dari aplikasi?';

  @override
  String exitAppMessage({required String appName}) {
    return 'Yakin ingin keluar dari $appName?';
  }

  @override
  String get exitAppCancel => 'Batal';

  @override
  String get exitAppConfirm => 'Keluar';

  @override
  String get inputShowPasswordTooltip => 'Tampilkan kata sandi';

  @override
  String get inputHidePasswordTooltip => 'Sembunyikan kata sandi';

  @override
  String get errorTitleFriendly => 'Ada kendala sebentar';

  @override
  String errorCodeLabel({required String code}) {
    return 'Kode: $code';
  }

  @override
  String get errorNetwork =>
      'Koneksi internet sedang terganggu. Pastikan perangkat terhubung lalu coba lagi.';

  @override
  String get errorTimeout =>
      'Respon server terlalu lama. Silakan coba kirim ulang sebentar lagi.';

  @override
  String get errorConnectionTimeout =>
      'Gagal terhubung ke server tepat waktu. Periksa koneksi Anda lalu coba lagi.';

  @override
  String get errorSendTimeout =>
      'Pengiriman data terlalu lama. Periksa koneksi Anda lalu coba lagi.';

  @override
  String get errorReceiveTimeout =>
      'Server terlalu lama membalas permintaan. Silakan coba beberapa saat lagi.';

  @override
  String get errorBadCertificate =>
      'Koneksi aman ke server tidak dapat diverifikasi. Coba gunakan jaringan tepercaya.';

  @override
  String get errorCancelled => 'Permintaan dibatalkan.';

  @override
  String get errorUnauthorized =>
      'Sesi Anda sudah berakhir. Silakan masuk kembali untuk melanjutkan.';

  @override
  String get errorForbidden =>
      'Anda tidak memiliki akses untuk melakukan tindakan ini.';

  @override
  String get errorNotFound => 'Data atau halaman yang diminta tidak ditemukan.';

  @override
  String get errorServer =>
      'Server sedang sibuk memproses permintaan. Mohon coba beberapa saat lagi.';

  @override
  String get errorDataFormat =>
      'Data dari server belum bisa dibaca dengan benar. Coba muat ulang atau hubungi tim dukungan bila terus berulang.';

  @override
  String get errorUnexpected =>
      'Permintaan belum bisa diproses saat ini. Silakan coba lagi.';

  @override
  String get navHome => 'Beranda';

  @override
  String get navExample => 'Arsitektur';

  @override
  String get navSettings => 'Pengaturan';

  @override
  String get homeHeroTitle => 'Flutter Blueprint';

  @override
  String homeHeroSubtitle({required String env}) {
    return 'Lingkungan aktif: $env';
  }

  @override
  String get homeSegmentShowcase => 'Komponen';

  @override
  String get homeSegmentLayout => 'Panduan Layout';

  @override
  String get homeSearchHint => 'Cari komponen atau token...';

  @override
  String get homeCounterLabel => 'Penghitung Interaktif';

  @override
  String get homeQuantityLabel => 'Contoh Stepper';

  @override
  String get homeOverflowSample =>
      'Ini adalah teks panjang untuk mendemonstrasikan AppOverflowTooltip saat teks terpotong ketika disentuh lama atau diarahkan kursor.';

  @override
  String get homeStickyCta => 'Buka Demo Arsitektur';

  @override
  String get homeLayoutSectionTitle => 'Struktur Edge-to-Edge & Adaptif';

  @override
  String get homeLayoutSectionBody =>
      'Gradien header mengalir penuh di belakang system bar sementara konten menjaga SafeArea internal, AppBreakpoints.readableMaxWidth, dan NavigationBar / NavigationRail adaptif.';

  @override
  String get examplePageTitle => 'Demo Arsitektur';

  @override
  String get exampleLoadSuccess => 'Muat Data Contoh';

  @override
  String get exampleLoadError => 'Simulasi Error API';

  @override
  String get exampleSimulateSchemaError => 'Simulasi Salah Tipe BE';

  @override
  String get exampleShowSnackBar => 'Tes Error SnackBar';

  @override
  String get exampleEmptyHint =>
      'Pilih salah satu aksi di atas untuk melihat alur Cubit, Repository, dan Error UI.';

  @override
  String exampleItemValue({required String value}) {
    return '$value';
  }

  @override
  String get settingsTitle => 'Tampilan & Bahasa';

  @override
  String get settingsThemeToggle => 'Ganti Tema';

  @override
  String get settingsLocaleToggle => 'Ganti Bahasa';

  @override
  String settingsPlaceholderSubtitle({required String tab}) {
    return 'Utilitas dan preferensi $tab ditempatkan di sini.';
  }

  @override
  String get settingsOpenShowcase => 'Kembali ke Beranda';
}
