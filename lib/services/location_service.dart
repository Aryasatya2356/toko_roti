import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';

class LocationService {

  // Fungsi untuk mendapatkan lokasi saat ini
  Future<Position?> getCurrentLocation() async {
    // 1. Cek status izin lokasi
    var status = await Permission.location.status;

    // 2. Jika izin ditolak (denied), minta izin
    if (status.isDenied) {
      status = await Permission.location.request();
      if (status.isDenied) {
        // Jika pengguna tetap menolak
        print('Izin lokasi ditolak');
        return null;
      }
    }

    // 3. Jika izin ditolak permanen (misal, "Don't ask again")
    if (status.isPermanentlyDenied) {
      print('Izin lokasi ditolak permanen');
      // Kita bisa sarankan pengguna buka pengaturan HP
      openAppSettings();
      return null;
    }

    // 4. Jika izin DIBERIKAN (granted)
    try {
      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high, // Minta akurasi tinggi
      );
    } catch (e) {
      print("Error mengambil lokasi: $e");
      return null;
    }
  }
}