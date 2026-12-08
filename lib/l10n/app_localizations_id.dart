// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appTitle => 'Fleet Tracker';

  @override
  String get loginTitle => 'Masuk';

  @override
  String get loginSubtitle =>
      'Pantau setiap kendaraan armada Anda secara langsung.';

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Kata sandi';

  @override
  String get showPassword => 'Tampilkan kata sandi';

  @override
  String get hidePassword => 'Sembunyikan kata sandi';

  @override
  String get signInButton => 'Masuk';

  @override
  String demoAccountHint(String email, String password) {
    return 'Akun demo: $email / $password';
  }

  @override
  String get useDemoAccount => 'Pakai akun demo';

  @override
  String get navMap => 'Peta';

  @override
  String get navHistory => 'Riwayat';

  @override
  String get navSettings => 'Pengaturan';

  @override
  String get statusMoving => 'Bergerak';

  @override
  String get statusIdle => 'Diam';

  @override
  String get statusOffline => 'Offline';

  @override
  String statusCount(int count, String status) {
    return '$count $status';
  }

  @override
  String vehicleMarkerLabel(String name, String status) {
    return '$name, $status';
  }

  @override
  String get mapConnecting => 'Menghubungkan ke armada…';

  @override
  String get mapReconnecting => 'Koneksi terputus. Menghubungkan ulang…';

  @override
  String get mapEmptyTitle => 'Belum ada kendaraan yang melapor';

  @override
  String get mapEmptyBody =>
      'Kendaraan muncul di peta begitu mengirim posisi pertamanya.';

  @override
  String get myLocation => 'Tampilkan lokasi saya';

  @override
  String get turnOnSimulator => 'Aktifkan simulator';

  @override
  String get tryAgain => 'Coba lagi';

  @override
  String get openSettings => 'Buka pengaturan';

  @override
  String get turnOnLocation => 'Aktifkan lokasi';

  @override
  String get errorTitle => 'Terjadi masalah';

  @override
  String get locationRationaleTitle => 'Gunakan lokasi Anda?';

  @override
  String get locationRationaleBody =>
      'Fleet Tracker memakai lokasi perangkat ini hanya untuk memusatkan peta ke posisi Anda. Lokasi tidak dikirim ke server dan tidak pernah dibaca di latar belakang.';

  @override
  String get notNow => 'Nanti saja';

  @override
  String get continueLabel => 'Lanjutkan';

  @override
  String get speedLabel => 'Kecepatan';

  @override
  String get batteryLabel => 'Baterai';

  @override
  String get lastSeenLabel => 'Terakhir terlihat';

  @override
  String speedValue(int speed) {
    return '$speed km/j';
  }

  @override
  String batteryValue(int percent) {
    return '$percent%';
  }

  @override
  String get notReported => 'Tidak dilaporkan';

  @override
  String get lastSeenJustNow => 'Baru saja';

  @override
  String lastSeenMinutes(int minutes) {
    return '$minutes menit lalu';
  }

  @override
  String lastSeenHours(int hours) {
    return '$hours jam lalu';
  }

  @override
  String get viewRouteHistory => 'Lihat riwayat rute';

  @override
  String get historyTitle => 'Riwayat rute';

  @override
  String get vehicleLabel => 'Kendaraan';

  @override
  String get historyPickTitle => 'Pilih kendaraan';

  @override
  String get historyPickBody =>
      'Pilih kendaraan dan rentang waktu untuk memutar ulang perjalanannya.';

  @override
  String get rangeToday => 'Hari ini';

  @override
  String get rangeLast24h => '24 jam terakhir';

  @override
  String get rangePickDate => 'Tanggal';

  @override
  String get historyEmptyTitle => 'Tidak ada rute pada rentang ini';

  @override
  String get historyEmptyBody =>
      'Kendaraan ini tidak melaporkan posisi pada periode tersebut.';

  @override
  String get changeRange => 'Tampilkan 24 jam terakhir';

  @override
  String get historyLoading => 'Memuat rute…';

  @override
  String get play => 'Putar';

  @override
  String get pause => 'Jeda';

  @override
  String playbackSpeed(int speed) {
    return 'Kecepatan putar $speed×';
  }

  @override
  String get distanceLabel => 'Jarak';

  @override
  String get tripsLabel => 'Trip';

  @override
  String get stopsLabel => 'Berhenti';

  @override
  String distanceValue(String km) {
    return '$km km';
  }

  @override
  String get replaySlider => 'Posisi pemutaran';

  @override
  String get settingsTitle => 'Pengaturan';

  @override
  String get sectionDemo => 'Demo';

  @override
  String get simulatorTitle => 'Simulator kendaraan';

  @override
  String get simulatorSubtitle =>
      'Tampilkan kendaraan virtual alih-alih terhubung ke server.';

  @override
  String get simulatedVehiclesTitle => 'Jumlah kendaraan simulasi';

  @override
  String get sectionAppearance => 'Tampilan';

  @override
  String get themeTitle => 'Tema';

  @override
  String get themeSystem => 'Sistem';

  @override
  String get themeLight => 'Terang';

  @override
  String get themeDark => 'Gelap';

  @override
  String get sectionPrivacy => 'Privasi';

  @override
  String get locationTitle => 'Lokasi perangkat';

  @override
  String get locationAllowed => 'Diizinkan';

  @override
  String get locationNotAllowed => 'Belum diizinkan — ketuk untuk mengizinkan';

  @override
  String get locationBlocked => 'Diblokir — buka pengaturan sistem';

  @override
  String get locationServiceOff => 'Lokasi perangkat sedang mati';

  @override
  String get retentionTitle => 'Riwayat lokasi disimpan di perangkat';

  @override
  String retentionValue(int days) {
    return '$days hari';
  }

  @override
  String get sectionAccount => 'Akun';

  @override
  String signedInAs(String email) {
    return 'Masuk sebagai $email';
  }

  @override
  String get signOut => 'Keluar';

  @override
  String get errorNetwork =>
      'Tidak dapat terhubung ke server. Periksa koneksi Anda.';

  @override
  String get errorServer =>
      'Server sedang bermasalah. Coba lagi sebentar lagi.';

  @override
  String get errorInvalidCredentials => 'Email atau kata sandi salah.';

  @override
  String get errorSessionExpired => 'Sesi Anda berakhir. Silakan masuk lagi.';

  @override
  String get errorCache => 'Gagal membaca data yang tersimpan di perangkat.';

  @override
  String get errorExport => 'Gagal mengekspor laporan di perangkat ini.';

  @override
  String get errorRealtimeNotConfigured =>
      'Belum ada sumber data langsung. Aktifkan simulator, atau isi WS_URL di file env.';

  @override
  String get errorLocationServiceDisabled => 'Lokasi perangkat sedang mati.';

  @override
  String get errorLocationPermission =>
      'Izin lokasi diperlukan untuk menampilkan posisi Anda.';

  @override
  String get errorLocationPermissionPermanent =>
      'Izin lokasi diblokir. Izinkan melalui pengaturan sistem.';

  @override
  String get errorUnexpected => 'Terjadi kesalahan. Silakan coba lagi.';

  @override
  String get validationEmptyEmail => 'Masukkan email Anda.';

  @override
  String get validationInvalidEmail => 'Masukkan alamat email yang valid.';

  @override
  String get validationEmptyPassword => 'Masukkan kata sandi Anda.';

  @override
  String get validationInvalidTimeRange =>
      'Akhir rentang harus setelah awal rentang.';

  @override
  String get validationTimeRangeTooLong => 'Pilih rentang maksimal 7 hari.';

  @override
  String get validationVehicleCountOutOfRange =>
      'Pilih antara 1 sampai 500 kendaraan.';

  @override
  String get validationEmptyGeofenceName => 'Masukkan nama zona.';

  @override
  String get validationGeofenceRadiusOutOfRange =>
      'Pilih radius antara 10 m dan 50 km.';

  @override
  String get validationPolygonTooFewVertices =>
      'Zona membutuhkan minimal 3 titik.';

  @override
  String get validationPolygonSelfIntersecting =>
      'Sisi-sisi zona tidak boleh saling bersilangan.';

  @override
  String get validationReportDayInFuture =>
      'Pilih hari ini atau hari sebelumnya.';

  @override
  String get navZones => 'Zona';

  @override
  String get zonesTitle => 'Zona';

  @override
  String get zonesTabList => 'Zona';

  @override
  String get zonesTabActivity => 'Hari ini';

  @override
  String get zonesEmptyTitle => 'Belum ada zona';

  @override
  String get zonesEmptyBody =>
      'Gambar zona untuk melihat kapan kendaraan masuk atau keluar.';

  @override
  String get newZone => 'Zona baru';

  @override
  String get editZone => 'Ubah zona';

  @override
  String zoneCircleSummary(String radius) {
    return 'Lingkaran · $radius';
  }

  @override
  String zonePolygonSummary(int count) {
    return 'Poligon · $count titik';
  }

  @override
  String get zoneShapeCircle => 'Lingkaran';

  @override
  String get zoneShapePolygon => 'Poligon';

  @override
  String get zoneNameLabel => 'Nama zona';

  @override
  String zoneRadiusLabel(String radius) {
    return 'Radius: $radius';
  }

  @override
  String get zoneCircleHint => 'Ketuk peta untuk menentukan titik pusat.';

  @override
  String zonePolygonHint(int count) {
    return 'Ketuk peta untuk menambah titik ($count titik).';
  }

  @override
  String get undoPoint => 'Batalkan titik terakhir';

  @override
  String get clearPoints => 'Hapus semua titik';

  @override
  String get save => 'Simpan';

  @override
  String get delete => 'Hapus';

  @override
  String get cancel => 'Batal';

  @override
  String deleteZoneTitle(String name) {
    return 'Hapus \"$name\"?';
  }

  @override
  String get deleteZoneBody => 'Riwayat masuk dan keluarnya juga akan dihapus.';

  @override
  String get zoneNotFound => 'Zona ini sudah tidak ada.';

  @override
  String get activityEmptyTitle => 'Belum ada aktivitas hari ini';

  @override
  String get activityEmptyBody =>
      'Kendaraan yang masuk atau keluar zona akan muncul di sini.';

  @override
  String geofenceEntered(String vehicle, String zone) {
    return '$vehicle masuk $zone';
  }

  @override
  String geofenceExited(String vehicle, String zone) {
    return '$vehicle keluar dari $zone';
  }

  @override
  String geofenceMoreEvents(String message, int count) {
    return '$message (+$count lainnya)';
  }

  @override
  String distanceMeters(int meters) {
    return '$meters m';
  }

  @override
  String distanceKilometers(String km) {
    return '$km km';
  }

  @override
  String get dailyReportTitle => 'Laporan harian';

  @override
  String get reportPreviousDay => 'Hari sebelumnya';

  @override
  String get reportNextDay => 'Hari berikutnya';

  @override
  String get reportLoading => 'Menyusun laporan…';

  @override
  String get reportEmptyTitle => 'Belum ada kendaraan';

  @override
  String get reportEmptyBody => 'Armada belum memiliki kendaraan.';

  @override
  String get reportFleetTitle => 'Total armada';

  @override
  String get reportActiveTime => 'Waktu aktif';

  @override
  String get reportAvgSpeed => 'Rata-rata';

  @override
  String reportReporting(int count, int total) {
    return '$count dari $total kendaraan melapor';
  }

  @override
  String get reportNoData => 'Tidak ada data pada hari ini';

  @override
  String get reportParked => 'Parkir sepanjang hari';

  @override
  String reportActive(String duration) {
    return '$duration aktif';
  }

  @override
  String reportTrips(int count) {
    return '$count perjalanan';
  }

  @override
  String reportStops(int count) {
    return '$count kali berhenti';
  }

  @override
  String get exportCsv => 'Ekspor CSV';

  @override
  String get trackShareMenu => 'Ekspor atau bagikan rute ini';

  @override
  String get exportGpx => 'Ekspor GPX';

  @override
  String get exportGeoJson => 'Ekspor GeoJSON';

  @override
  String get createShareLink => 'Buat tautan berbagi…';

  @override
  String get shareLinkValidityTitle => 'Tautan berlaku selama';

  @override
  String get shareLinkOneHour => '1 jam';

  @override
  String get shareLinkOneDay => '24 jam';

  @override
  String get shareLinkSevenDays => '7 hari';

  @override
  String get shareLinkReadyTitle => 'Tautan siap dibagikan';

  @override
  String shareLinkExpires(String time) {
    return 'Siapa pun yang punya tautan ini bisa melihat rute ini sampai $time.';
  }

  @override
  String shareLinkMessage(String vehicle, String url, String time) {
    return 'Rute $vehicle: $url (berlaku sampai $time)';
  }

  @override
  String get copyLink => 'Salin';

  @override
  String get linkCopied => 'Tautan disalin';

  @override
  String get share => 'Bagikan';

  @override
  String get close => 'Tutup';

  @override
  String get validationEmptyTrack =>
      'Tidak ada rute untuk diekspor pada waktu ini.';

  @override
  String durationMinutes(int minutes) {
    return '$minutes mnt';
  }

  @override
  String durationHoursMinutes(int hours, String minutes) {
    return '$hours j $minutes mnt';
  }

  @override
  String get driverNotificationTitle => 'Mode pengemudi aktif';

  @override
  String get driverNotificationText =>
      'Mengirim lokasi kendaraan ini ke armada.';

  @override
  String get driverStart => 'Mulai shift';

  @override
  String get driverEnd => 'Akhiri shift';

  @override
  String driverOnShift(String vehicle) {
    return 'Shift sebagai $vehicle';
  }

  @override
  String driverSince(String time) {
    return 'Sejak $time';
  }

  @override
  String driverQueued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lokasi menunggu dikirim',
      zero: 'Semua sudah terkirim',
    );
    return '$_temp0';
  }

  @override
  String driverLastSent(String time) {
    return 'Terakhir dikirim $time';
  }

  @override
  String get driverNothingSent => 'Belum ada yang dikirim';

  @override
  String get driverSendNow => 'Kirim sekarang';

  @override
  String get driverRetrying => 'Akan dicoba lagi secara otomatis.';

  @override
  String get driverForegroundOnly => 'Hanya mengirim saat aplikasi terbuka';

  @override
  String get driverForegroundOnlyBody =>
      'Izinkan lokasi \"Sepanjang waktu\" agar tetap mengirim di latar belakang.';

  @override
  String get driverBackgroundTitle => 'Tetap mengirim di latar belakang?';

  @override
  String get driverBackgroundBody =>
      'Selama shift, Fleet Tracker mengirim lokasi kendaraan ini meskipun aplikasi ditutup atau layar mati, agar peta armada tetap terbaru. Pengiriman berhenti saat Anda mengakhiri shift. Di Android, pilih \"Izinkan sepanjang waktu\" di layar berikutnya.';

  @override
  String get driverOnlyWhileOpen => 'Hanya saat terbuka';

  @override
  String get errorDriverAccount =>
      'Ini akun pengemudi. Gunakan Masuk sebagai pengemudi di bawah.';

  @override
  String get errorAdminAccount =>
      'Ini akun admin. Kembali ke halaman masuk admin.';

  @override
  String get loginDriverPrompt => 'Mengemudikan kendaraan hari ini?';

  @override
  String get loginAsDriver => 'Masuk sebagai pengemudi';

  @override
  String get loginAsAdmin => 'Admin armada? Masuk di sini';

  @override
  String get driverLoginTitle => 'Masuk pengemudi';

  @override
  String get driverLoginSubtitle =>
      'Masuk, lalu pilih kendaraan yang Anda kemudikan.';

  @override
  String driverGreeting(String name) {
    return 'Halo, $name';
  }

  @override
  String get driverChooseVehicle =>
      'Kendaraan mana yang Anda kemudikan? Ponsel ini mengirim lokasinya sampai Anda mengakhiri shift.';

  @override
  String get driverSearchVehicle => 'Cari nama atau pelat';

  @override
  String get driveTitle => 'Sedang shift';

  @override
  String get driverEndConfirmTitle => 'Akhiri shift?';

  @override
  String get driverEndConfirmBody =>
      'Kendaraan berhenti menampilkan lokasi Anda. Data yang belum terkirim dikirim sekarang.';

  @override
  String get signOutEndsShift => 'Sekaligus mengakhiri shift Anda';

  @override
  String get validationEmptyStopName => 'Beri nama tujuan ini.';

  @override
  String get validationAssignDayInPast =>
      'Hari itu sudah lewat. Pilih hari ini atau sesudahnya.';

  @override
  String validationTooManyStops(int max) {
    return 'Satu kendaraan paling banyak $max tujuan dalam sehari.';
  }

  @override
  String get assignStops => 'Atur tujuan';

  @override
  String assignStopsTitle(String vehicle) {
    return 'Tujuan $vehicle';
  }

  @override
  String get assignStopsEmpty =>
      'Belum ada tujuan untuk hari ini. Tambahkan yang pertama dengan Tambah tujuan.';

  @override
  String get assignStopsHint =>
      'Seret untuk mengubah urutan. Pengemudi mendatanginya dari atas ke bawah.';

  @override
  String get assignStopsSaved =>
      'Tujuan disimpan. Pengemudi menerimanya saat daftarnya dimuat ulang.';

  @override
  String assignStopsRemove(String name) {
    return 'Hapus $name';
  }

  @override
  String get assignStopsDiscardTitle => 'Buang perubahan?';

  @override
  String get assignStopsDiscardBody => 'Perubahan tujuan ini belum disimpan.';

  @override
  String get discard => 'Buang';

  @override
  String get keepEditing => 'Lanjut mengedit';

  @override
  String get driverDestinations => 'Tujuan';

  @override
  String driverDestinationsDone(int done, int total) {
    return '$done dari $total selesai';
  }

  @override
  String driverNext(String name) {
    return 'Berikutnya: $name';
  }

  @override
  String get driverNoDestinations =>
      'Belum ada tujuan untuk shift ini. Tambahkan sendiri dengan Tambah tujuan.';

  @override
  String get driverAllDone => 'Semua tujuan sudah dicapai.';

  @override
  String get driverWaitingForGps => 'Menunggu GPS untuk merencanakan rute.';

  @override
  String get driverPlanning => 'Merencanakan rute…';

  @override
  String driverRouteRoad(String distance, String duration) {
    return '$distance lewat jalan, sekitar $duration';
  }

  @override
  String driverRouteStraight(String distance, String duration) {
    return '$distance garis lurus, sekitar $duration. Rute jalan tidak tersedia.';
  }

  @override
  String get driverArrived => 'Sudah sampai';

  @override
  String driverArrivedAt(String time) {
    return 'Sampai pukul $time';
  }

  @override
  String get driverReroute => 'Rencanakan lagi';

  @override
  String get driverShowRoute => 'Tampilkan rute';

  @override
  String get driverAddStop => 'Tambah tujuan';

  @override
  String get driverOwnStop => 'Tujuan Anda';

  @override
  String get driverRemoveStop => 'Hapus tujuan';

  @override
  String get driverStopsOffline =>
      'Tidak dapat memperbarui tujuan. Menampilkan daftar tersimpan.';

  @override
  String get addStopTitle => 'Tambah tujuan';

  @override
  String get addStopHint => 'Geser peta sampai penanda tepat di lokasi.';

  @override
  String get stopNameLabel => 'Nama tujuan';
}
