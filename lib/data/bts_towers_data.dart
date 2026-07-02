import '../models/models.dart';

/// 100 BTS tower Telkomsel tersebar di seluruh Indonesia.
/// Koordinat & nama kota menggunakan lokasi nyata; status di-generate
/// deterministik dari seed agar stabil antar render.
///
/// Catatan data riil: Telkomsel mengoperasikan ~278.100 BTS per Q1 2025
/// (227.454 4G + 1.910 5G), menjangkau ~97% populasi Indonesia.
/// Daftar di bawah adalah sampel representatif untuk keperluan visualisasi peta.

final mockBtsTowers = <BtsTower>[
  // ── Jakarta (20) ──────────────────────────────────────────────────────────
  BtsTower(id: 'BTS-001', siteId: 'JKT-SDM-001', name: 'BTS Sudirman 1', technology: '5G', location: const Coordinates(latitude: -6.2088, longitude: 106.8456), city: 'Jakarta Selatan', province: 'DKI Jakarta', status: 'operational', coverageRadiusM: 1500),
  BtsTower(id: 'BTS-002', siteId: 'JKT-THM-002', name: 'BTS Thamrin', technology: '5G', location: const Coordinates(latitude: -6.1944, longitude: 106.8222), city: 'Jakarta Pusat', province: 'DKI Jakarta', status: 'operational', coverageRadiusM: 1500),
  BtsTower(id: 'BTS-003', siteId: 'JKT-KMG-003', name: 'BTS Kuningan', technology: '4G', location: const Coordinates(latitude: -6.2297, longitude: 106.8308), city: 'Jakarta Selatan', province: 'DKI Jakarta', status: 'degraded', coverageRadiusM: 1200),
  BtsTower(id: 'BTS-004', siteId: 'JKT-SNY-004', name: 'BTS Senayan', technology: '4G', location: const Coordinates(latitude: -6.2241, longitude: 106.8031), city: 'Jakarta Selatan', province: 'DKI Jakarta', status: 'maintenance', coverageRadiusM: 1200),
  BtsTower(id: 'BTS-005', siteId: 'JKT-KBM-005', name: 'BTS Kemang', technology: '4G', location: const Coordinates(latitude: -6.2614, longitude: 106.8131), city: 'Jakarta Selatan', province: 'DKI Jakarta', status: 'operational', coverageRadiusM: 1000),
  BtsTower(id: 'BTS-006', siteId: 'JKT-CKR-006', name: 'BTS Cikini', technology: '4G', location: const Coordinates(latitude: -6.1947, longitude: 106.8408), city: 'Jakarta Pusat', province: 'DKI Jakarta', status: 'operational', coverageRadiusM: 1000),
  BtsTower(id: 'BTS-007', siteId: 'JKT-MNT-007', name: 'BTS Menteng', technology: '5G', location: const Coordinates(latitude: -6.1956, longitude: 106.8316), city: 'Jakarta Pusat', province: 'DKI Jakarta', status: 'operational', coverageRadiusM: 1500),
  BtsTower(id: 'BTS-008', siteId: 'JKT-GDG-008', name: 'BTS Grogol', technology: '4G', location: const Coordinates(latitude: -6.1655, longitude: 106.7894), city: 'Jakarta Barat', province: 'DKI Jakarta', status: 'operational', coverageRadiusM: 1000),
  BtsTower(id: 'BTS-009', siteId: 'JTK-CKP-009', name: 'BTS Cengkareng', technology: '4G', location: const Coordinates(latitude: -6.1499, longitude: 106.7266), city: 'Jakarta Barat', province: 'DKI Jakarta', status: 'operational', coverageRadiusM: 1200),
  BtsTower(id: 'BTS-010', siteId: 'JKT-PRG-010', name: 'BTS Pulogadung', technology: '4G', location: const Coordinates(latitude: -6.1988, longitude: 106.8939), city: 'Jakarta Timur', province: 'DKI Jakarta', status: 'operational', coverageRadiusM: 1200),
  BtsTower(id: 'BTS-011', siteId: 'JKT-KLY-011', name: 'BTS Kelapa Gading', technology: '5G', location: const Coordinates(latitude: -6.1612, longitude: 106.8841), city: 'Jakarta Utara', province: 'DKI Jakarta', status: 'operational', coverageRadiusM: 1500),
  BtsTower(id: 'BTS-012', siteId: 'JKT-PLM-012', name: 'BTS Pluit', technology: '4G', location: const Coordinates(latitude: -6.1186, longitude: 106.7447), city: 'Jakarta Utara', province: 'DKI Jakarta', status: 'operational', coverageRadiusM: 1000),
  BtsTower(id: 'BTS-013', siteId: 'JKT-JGS-013', name: 'BTS Jagakarsa', technology: '4G', location: const Coordinates(latitude: -6.3132, longitude: 106.8217), city: 'Jakarta Selatan', province: 'DKI Jakarta', status: 'degraded', coverageRadiusM: 1000),
  BtsTower(id: 'BTS-014', siteId: 'JKT-TPR-014', name: 'BTS Tanjung Priok', technology: '4G', location: const Coordinates(latitude: -6.1077, longitude: 106.8814), city: 'Jakarta Utara', province: 'DKI Jakarta', status: 'operational', coverageRadiusM: 1200),
  BtsTower(id: 'BTS-015', siteId: 'JKT-CGR-015', name: 'BTS Ceger', technology: '4G', location: const Coordinates(latitude: -6.2654, longitude: 106.7669), city: 'Jakarta Selatan', province: 'DKI Jakarta', status: 'operational', coverageRadiusM: 1000),
  BtsTower(id: 'BTS-016', siteId: 'JKT-BKS-016', name: 'BTS Bekasi Barat', technology: '5G', location: const Coordinates(latitude: -6.2349, longitude: 106.9789), city: 'Bekasi', province: 'Jawa Barat', status: 'operational', coverageRadiusM: 1500),
  BtsTower(id: 'BTS-017', siteId: 'JKT-DPK-017', name: 'BTS Depok', technology: '4G', location: const Coordinates(latitude: -6.4025, longitude: 106.7942), city: 'Depok', province: 'Jawa Barat', status: 'operational', coverageRadiusM: 1200),
  BtsTower(id: 'BTS-018', siteId: 'JKT-TGR-018', name: 'BTS Tangerang', technology: '4G', location: const Coordinates(latitude: -6.1783, longitude: 106.6319), city: 'Tangerang', province: 'Banten', status: 'operational', coverageRadiusM: 1200),
  BtsTower(id: 'BTS-019', siteId: 'JKT-SRG-019', name: 'BTS Serpong', technology: '5G', location: const Coordinates(latitude: -6.3239, longitude: 106.6761), city: 'Tangerang Selatan', province: 'Banten', status: 'operational', coverageRadiusM: 1500),
  BtsTower(id: 'BTS-020', siteId: 'JKT-BKR-020', name: 'BTS Bogor', technology: '4G', location: const Coordinates(latitude: -6.5950, longitude: 106.8166), city: 'Bogor', province: 'Jawa Barat', status: 'maintenance', coverageRadiusM: 1200),

  // ── Jawa Barat (12) ───────────────────────────────────────────────────────
  BtsTower(id: 'BTS-021', siteId: 'JBR-BDG-021', name: 'BTS Bandung Pusat', technology: '5G', location: const Coordinates(latitude: -6.9175, longitude: 107.6191), city: 'Bandung', province: 'Jawa Barat', status: 'operational', coverageRadiusM: 1500),
  BtsTower(id: 'BTS-022', siteId: 'JBR-DMA-022', name: 'BTS Dago', technology: '4G', location: const Coordinates(latitude: -6.8888, longitude: 107.6133), city: 'Bandung', province: 'Jawa Barat', status: 'operational', coverageRadiusM: 1000),
  BtsTower(id: 'BTS-023', siteId: 'JBR-CMR-023', name: 'BTS Cimahi', technology: '4G', location: const Coordinates(latitude: -6.8722, longitude: 107.5411), city: 'Cimahi', province: 'Jawa Barat', status: 'operational', coverageRadiusM: 1000),
  BtsTower(id: 'BTS-024', siteId: 'JBR-SBG-024', name: 'BTS Sumedang', technology: '4G', location: const Coordinates(latitude: -6.8456, longitude: 107.9269), city: 'Sumedang', province: 'Jawa Barat', status: 'operational', coverageRadiusM: 1000),
  BtsTower(id: 'BTS-025', siteId: 'JBR-IRN-025', name: 'BTS Cirebon', technology: '4G', location: const Coordinates(latitude: -6.7333, longitude: 108.5500), city: 'Cirebon', province: 'Jawa Barat', status: 'operational', coverageRadiusM: 1200),
  BtsTower(id: 'BTS-026', siteId: 'JBR-TSK-026', name: 'BTS Tasikmalaya', technology: '4G', location: const Coordinates(latitude: -7.3274, longitude: 108.2207), city: 'Tasikmalaya', province: 'Jawa Barat', status: 'operational', coverageRadiusM: 1000),
  BtsTower(id: 'BTS-027', siteId: 'JBR-GRT-027', name: 'BTS Garut', technology: '4G', location: const Coordinates(latitude: -7.2279, longitude: 107.9077), city: 'Garut', province: 'Jawa Barat', status: 'operational', coverageRadiusM: 1000),
  BtsTower(id: 'BTS-028', siteId: 'JBR-SUK-028', name: 'BTS Sukabumi', technology: '4G', location: const Coordinates(latitude: -6.9277, longitude: 106.9300), city: 'Sukabumi', province: 'Jawa Barat', status: 'degraded', coverageRadiusM: 1000),
  BtsTower(id: 'BTS-029', siteId: 'JBR-PRK-029', name: 'BTS Purwakarta', technology: '4G', location: const Coordinates(latitude: -6.5556, longitude: 107.4264), city: 'Purwakarta', province: 'Jawa Barat', status: 'operational', coverageRadiusM: 1000),
  BtsTower(id: 'BTS-030', siteId: 'JBR-INK-030', name: 'BTS Indramayu', technology: '4G', location: const Coordinates(latitude: -6.3278, longitude: 108.3236), city: 'Indramayu', province: 'Jawa Barat', status: 'operational', coverageRadiusM: 1000),
  BtsTower(id: 'BTS-031', siteId: 'JBR-KRW-031', name: 'BTS Karawang', technology: '4G', location: const Coordinates(latitude: -6.3096, longitude: 107.3147), city: 'Karawang', province: 'Jawa Barat', status: 'operational', coverageRadiusM: 1000),
  BtsTower(id: 'BTS-032', siteId: 'JBR-BAN-032', name: 'BTS Banjar', technology: '4G', location: const Coordinates(latitude: -7.3650, longitude: 108.5600), city: 'Banjar', province: 'Jawa Barat', status: 'operational', coverageRadiusM: 1000),

  // ── Jawa Tengah & DIY (12) ────────────────────────────────────────────────
  BtsTower(id: 'BTS-033', siteId: 'JT-SMG-033', name: 'BTS Semarang Tengah', technology: '5G', location: const Coordinates(latitude: -6.9667, longitude: 110.4167), city: 'Semarang', province: 'Jawa Tengah', status: 'operational', coverageRadiusM: 1500),
  BtsTower(id: 'BTS-034', siteId: 'JT-JOG-034', name: 'BTS Yogyakarta Malioboro', technology: '5G', location: const Coordinates(latitude: -7.7975, longitude: 110.3700), city: 'Yogyakarta', province: 'DI Yogyakarta', status: 'operational', coverageRadiusM: 1500),
  BtsTower(id: 'BTS-035', siteId: 'JT-SLO-035', name: 'BTS Solo', technology: '4G', location: const Coordinates(latitude: -7.5755, longitude: 110.8242), city: 'Surakarta', province: 'Jawa Tengah', status: 'operational', coverageRadiusM: 1200),
  BtsTower(id: 'BTS-036', siteId: 'JT-SRG-036', name: 'BTS Surakarta Utara', technology: '4G', location: const Coordinates(latitude: -7.5500, longitude: 110.8500), city: 'Surakarta', province: 'Jawa Tengah', status: 'operational', coverageRadiusM: 1000),
  BtsTower(id: 'BTS-037', siteId: 'JT-PEK-037', name: 'BTS Pekalongan', technology: '4G', location: const Coordinates(latitude: -6.8886, longitude: 109.6750), city: 'Pekalongan', province: 'Jawa Tengah', status: 'operational', coverageRadiusM: 1000),
  BtsTower(id: 'BTS-038', siteId: 'JT-TGL-038', name: 'BTS Tegal', technology: '4G', location: const Coordinates(latitude: -6.8694, longitude: 109.1402), city: 'Tegal', province: 'Jawa Tengah', status: 'operational', coverageRadiusM: 1000),
  BtsTower(id: 'BTS-039', siteId: 'JT-PUR-039', name: 'BTS Purwokerto', technology: '4G', location: const Coordinates(latitude: -7.4288, longitude: 109.2444), city: 'Purwokerto', province: 'Jawa Tengah', status: 'operational', coverageRadiusM: 1000),
  BtsTower(id: 'BTS-040', siteId: 'JT-KLA-040', name: 'BTS Klaten', technology: '4G', location: const Coordinates(latitude: -7.7050, longitude: 110.5950), city: 'Klaten', province: 'Jawa Tengah', status: 'operational', coverageRadiusM: 1000),
  BtsTower(id: 'BTS-041', siteId: 'JT-MGL-041', name: 'BTS Magelang', technology: '4G', location: const Coordinates(latitude: -7.4706, longitude: 110.2167), city: 'Magelang', province: 'Jawa Tengah', status: 'operational', coverageRadiusM: 1000),
  BtsTower(id: 'BTS-042', siteId: 'JT-CIL-042', name: 'BTS Cilacap', technology: '4G', location: const Coordinates(latitude: -7.7264, longitude: 109.0094), city: 'Cilacap', province: 'Jawa Tengah', status: 'degraded', coverageRadiusM: 1000),
  BtsTower(id: 'BTS-043', siteId: 'JT-SLA-043', name: 'BTS Salatiga', technology: '4G', location: const Coordinates(latitude: -7.3319, longitude: 110.5075), city: 'Salatiga', province: 'Jawa Tengah', status: 'operational', coverageRadiusM: 1000),
  BtsTower(id: 'BTS-044', siteId: 'JT-KDU-044', name: 'BTS Kudus', technology: '4G', location: const Coordinates(latitude: -6.8050, longitude: 110.8406), city: 'Kudus', province: 'Jawa Tengah', status: 'operational', coverageRadiusM: 1000),

  // ── Jawa Timur (12) ───────────────────────────────────────────────────────
  BtsTower(id: 'BTS-045', siteId: 'JT-SBY-045', name: 'BTS Surabaya Pusat', technology: '5G', location: const Coordinates(latitude: -7.2575, longitude: 112.7521), city: 'Surabaya', province: 'Jawa Timur', status: 'operational', coverageRadiusM: 1500),
  BtsTower(id: 'BTS-046', siteId: 'JT-MDN-046', name: 'BTS Malang', technology: '5G', location: const Coordinates(latitude: -7.9666, longitude: 112.6326), city: 'Malang', province: 'Jawa Timur', status: 'operational', coverageRadiusM: 1500),
  BtsTower(id: 'BTS-047', siteId: 'JT-SID-047', name: 'BTS Sidoarjo', technology: '4G', location: const Coordinates(latitude: -7.4478, longitude: 112.7183), city: 'Sidoarjo', province: 'Jawa Timur', status: 'operational', coverageRadiusM: 1200),
  BtsTower(id: 'BTS-048', siteId: 'JT-GRS-048', name: 'BTS Gresik', technology: '4G', location: const Coordinates(latitude: -7.1567, longitude: 112.6550), city: 'Gresik', province: 'Jawa Timur', status: 'operational', coverageRadiusM: 1000),
  BtsTower(id: 'BTS-049', siteId: 'JT-MJR-049', name: 'BTS Mojokerto', technology: '4G', location: const Coordinates(latitude: -7.4706, longitude: 112.4339), city: 'Mojokerto', province: 'Jawa Timur', status: 'operational', coverageRadiusM: 1000),
  BtsTower(id: 'BTS-050', siteId: 'JT-JMB-050', name: 'BTS Jember', technology: '4G', location: const Coordinates(latitude: -8.1815, longitude: 113.6631), city: 'Jember', province: 'Jawa Timur', status: 'operational', coverageRadiusM: 1000),
  BtsTower(id: 'BTS-051', siteId: 'JT-KDR-051', name: 'BTS Kediri', technology: '4G', location: const Coordinates(latitude: -7.8480, longitude: 112.0178), city: 'Kediri', province: 'Jawa Timur', status: 'operational', coverageRadiusM: 1000),
  BtsTower(id: 'BTS-052', siteId: 'JT-MDN-052', name: 'BTS Madiun', technology: '4G', location: const Coordinates(latitude: -7.6297, longitude: 111.5239), city: 'Madiun', province: 'Jawa Timur', status: 'operational', coverageRadiusM: 1000),
  BtsTower(id: 'BTS-053', siteId: 'JT-PSR-053', name: 'BTS Pasuruan', technology: '4G', location: const Coordinates(latitude: -7.6453, longitude: 112.9075), city: 'Pasuruan', province: 'Jawa Timur', status: 'operational', coverageRadiusM: 1000),
  BtsTower(id: 'BTS-054', siteId: 'JT-BNW-054', name: 'BTS Banyuwangi', technology: '4G', location: const Coordinates(latitude: -8.2192, longitude: 114.3692), city: 'Banyuwangi', province: 'Jawa Timur', status: 'maintenance', coverageRadiusM: 1000),
  BtsTower(id: 'BTS-055', siteId: 'JT-TBN-055', name: 'BTS Tuban', technology: '4G', location: const Coordinates(latitude: -6.9700, longitude: 112.0392), city: 'Tuban', province: 'Jawa Timur', status: 'operational', coverageRadiusM: 1000),
  BtsTower(id: 'BTS-056', siteId: 'JT-PON-056', name: 'BTS Ponorogo', technology: '4G', location: const Coordinates(latitude: -7.6928, longitude: 111.4639), city: 'Ponorogo', province: 'Jawa Timur', status: 'operational', coverageRadiusM: 1000),

  // ── Banten (4) ────────────────────────────────────────────────────────────
  BtsTower(id: 'BTS-057', siteId: 'BTN-SRG-057', name: 'BTS Serang', technology: '4G', location: const Coordinates(latitude: -6.1200, longitude: 106.1503), city: 'Serang', province: 'Banten', status: 'operational', coverageRadiusM: 1200),
  BtsTower(id: 'BTS-058', siteId: 'BTN-CGR-058', name: 'BTS Cilegon', technology: '4G', location: const Coordinates(latitude: -6.0027, longitude: 106.0114), city: 'Cilegon', province: 'Banten', status: 'operational', coverageRadiusM: 1000),
  BtsTower(id: 'BTS-059', siteId: 'BTN-ANY-059', name: 'BTS Anyer', technology: '4G', location: const Coordinates(latitude: -6.0789, longitude: 105.8850), city: 'Anyer', province: 'Banten', status: 'operational', coverageRadiusM: 1000),
  BtsTower(id: 'BTS-060', siteId: 'BTN-LMP-060', name: 'BTS Lampung Border', technology: '4G', location: const Coordinates(latitude: -5.9000, longitude: 105.5000), city: 'Bakauheni', province: 'Banten', status: 'operational', coverageRadiusM: 1000),

  // ── Bali & Nusa Tenggara (5) ──────────────────────────────────────────────
  BtsTower(id: 'BTS-061', siteId: 'BL-DPS-061', name: 'BTS Denpasar', technology: '5G', location: const Coordinates(latitude: -8.6705, longitude: 115.2126), city: 'Denpasar', province: 'Bali', status: 'operational', coverageRadiusM: 1500),
  BtsTower(id: 'BTS-062', siteId: 'BL-KUT-062', name: 'BTS Kuta', technology: '5G', location: const Coordinates(latitude: -8.7186, longitude: 115.1686), city: 'Badung', province: 'Bali', status: 'operational', coverageRadiusM: 1500),
  BtsTower(id: 'BTS-063', siteId: 'BL-UBD-063', name: 'BTS Ubud', technology: '4G', location: const Coordinates(latitude: -8.5069, longitude: 115.2625), city: 'Gianyar', province: 'Bali', status: 'operational', coverageRadiusM: 1000),
  BtsTower(id: 'BTS-064', siteId: 'NTB-MTR-064', name: 'BTS Mataram', technology: '4G', location: const Coordinates(latitude: -8.5833, longitude: 116.1167), city: 'Mataram', province: 'NTB', status: 'operational', coverageRadiusM: 1200),
  BtsTower(id: 'BTS-065', siteId: 'NTT-KP-065', name: 'BTS Kupang', technology: '4G', location: const Coordinates(latitude: -10.1772, longitude: 123.6070), city: 'Kupang', province: 'NTT', status: 'operational', coverageRadiusM: 1200),

  // ── Sumatera (10) ─────────────────────────────────────────────────────────
  BtsTower(id: 'BTS-066', siteId: 'SM-MDN-066', name: 'BTS Medan Kota', technology: '5G', location: const Coordinates(latitude: 3.5952, longitude: 98.6722), city: 'Medan', province: 'Sumatera Utara', status: 'operational', coverageRadiusM: 1500),
  BtsTower(id: 'BTS-067', siteId: 'SM-PLG-067', name: 'BTS Palembang', technology: '5G', location: const Coordinates(latitude: -2.9761, longitude: 104.7754), city: 'Palembang', province: 'Sumatera Selatan', status: 'operational', coverageRadiusM: 1500),
  BtsTower(id: 'BTS-068', siteId: 'SM-PEK-068', name: 'BTS Pekanbaru', technology: '4G', location: const Coordinates(latitude: 0.5071, longitude: 101.4478), city: 'Pekanbaru', province: 'Riau', status: 'operational', coverageRadiusM: 1200),
  BtsTower(id: 'BTS-069', siteId: 'SM-PDG-069', name: 'BTS Padang', technology: '4G', location: const Coordinates(latitude: -0.9492, longitude: 100.3543), city: 'Padang', province: 'Sumatera Barat', status: 'operational', coverageRadiusM: 1200),
  BtsTower(id: 'BTS-070', siteId: 'SM-JMB-070', name: 'BTS Jambi', technology: '4G', location: const Coordinates(latitude: -1.6101, longitude: 103.6131), city: 'Jambi', province: 'Jambi', status: 'operational', coverageRadiusM: 1000),
  BtsTower(id: 'BTS-071', siteId: 'SM-BNG-071', name: 'BTS Bengkulu', technology: '4G', location: const Coordinates(latitude: -3.8004, longitude: 102.2655), city: 'Bengkulu', province: 'Bengkulu', status: 'operational', coverageRadiusM: 1000),
  BtsTower(id: 'BTS-072', siteId: 'SM-BTM-072', name: 'BTS Batam', technology: '4G', location: const Coordinates(latitude: 1.0456, longitude: 104.0305), city: 'Batam', province: 'Kepri', status: 'operational', coverageRadiusM: 1200),
  BtsTower(id: 'BTS-073', siteId: 'SM-LKG-073', name: 'BTS Lampung', technology: '4G', location: const Coordinates(latitude: -5.4500, longitude: 105.2667), city: 'Bandar Lampung', province: 'Lampung', status: 'degraded', coverageRadiusM: 1000),
  BtsTower(id: 'BTS-074', siteId: 'SM-ACE-074', name: 'BTS Banda Aceh', technology: '4G', location: const Coordinates(latitude: 5.5483, longitude: 95.3238), city: 'Banda Aceh', province: 'Aceh', status: 'operational', coverageRadiusM: 1000),
  BtsTower(id: 'BTS-075', siteId: 'SM-PSR-075', name: 'BTS Pangkalpinang', technology: '4G', location: const Coordinates(latitude: -2.1316, longitude: 106.1169), city: 'Pangkalpinang', province: 'Babel', status: 'operational', coverageRadiusM: 1000),

  // ── Kalimantan (6) ────────────────────────────────────────────────────────
  BtsTower(id: 'BTS-076', siteId: 'KL-SMR-076', name: 'BTS Samarinda', technology: '4G', location: const Coordinates(latitude: -0.5022, longitude: 117.1536), city: 'Samarinda', province: 'Kalimantan Timur', status: 'operational', coverageRadiusM: 1200),
  BtsTower(id: 'BTS-077', siteId: 'KL-BPN-077', name: 'BTS Balikpapan', technology: '4G', location: const Coordinates(latitude: -1.2379, longitude: 116.8529), city: 'Balikpapan', province: 'Kalimantan Timur', status: 'operational', coverageRadiusM: 1200),
  BtsTower(id: 'BTS-078', siteId: 'KL-BJM-078', name: 'BTS Banjarmasin', technology: '4G', location: const Coordinates(latitude: -3.3186, longitude: 114.5944), city: 'Banjarmasin', province: 'Kalimantan Selatan', status: 'operational', coverageRadiusM: 1200),
  BtsTower(id: 'BTS-079', siteId: 'KL-PTK-079', name: 'BTS Pontianak', technology: '4G', location: const Coordinates(latitude: -0.0263, longitude: 109.3425), city: 'Pontianak', province: 'Kalimantan Barat', status: 'operational', coverageRadiusM: 1200),
  BtsTower(id: 'BTS-080', siteId: 'KL-PLK-080', name: 'BTS Palangkaraya', technology: '4G', location: const Coordinates(latitude: -2.2096, longitude: 113.9108), city: 'Palangkaraya', province: 'Kalimantan Tengah', status: 'operational', coverageRadiusM: 1000),
  BtsTower(id: 'BTS-081', siteId: 'KL-TJN-081', name: 'BTS Tanjung Selor', technology: '4G', location: const Coordinates(latitude: 2.8333, longitude: 117.3333), city: 'Tanjung Selor', province: 'Kalimantan Utara', status: 'operational', coverageRadiusM: 1000),

  // ── Sulawesi (6) ──────────────────────────────────────────────────────────
  BtsTower(id: 'BTS-082', siteId: 'SL-MKS-082', name: 'BTS Makassar', technology: '5G', location: const Coordinates(latitude: -5.1477, longitude: 119.4327), city: 'Makassar', province: 'Sulawesi Selatan', status: 'operational', coverageRadiusM: 1500),
  BtsTower(id: 'BTS-083', siteId: 'SL-MDO-083', name: 'BTS Manado', technology: '4G', location: const Coordinates(latitude: 1.4748, longitude: 124.8421), city: 'Manado', province: 'Sulawesi Utara', status: 'operational', coverageRadiusM: 1200),
  BtsTower(id: 'BTS-084', siteId: 'SL-PLU-084', name: 'BTS Palu', technology: '4G', location: const Coordinates(latitude: -0.8916, longitude: 119.8707), city: 'Palu', province: 'Sulawesi Tengah', status: 'operational', coverageRadiusM: 1000),
  BtsTower(id: 'BTS-085', siteId: 'SL-KND-085', name: 'BTS Kendari', technology: '4G', location: const Coordinates(latitude: -3.9985, longitude: 122.5130), city: 'Kendari', province: 'Sulawesi Tenggara', status: 'operational', coverageRadiusM: 1000),
  BtsTower(id: 'BTS-086', siteId: 'SL-GTO-086', name: 'BTS Gorontalo', technology: '4G', location: const Coordinates(latitude: 0.5435, longitude: 123.0568), city: 'Gorontalo', province: 'Gorontalo', status: 'operational', coverageRadiusM: 1000),
  BtsTower(id: 'BTS-087', siteId: 'SL-MJM-087', name: 'BTS Mamuju', technology: '4G', location: const Coordinates(latitude: -2.6748, longitude: 118.8885), city: 'Mamuju', province: 'Sulawesi Barat', status: 'operational', coverageRadiusM: 1000),

  // ── Maluku & Papua (6) ────────────────────────────────────────────────────
  BtsTower(id: 'BTS-088', siteId: 'ML-AMB-088', name: 'BTS Ambon', technology: '4G', location: const Coordinates(latitude: -3.6954, longitude: 128.1814), city: 'Ambon', province: 'Maluku', status: 'operational', coverageRadiusM: 1000),
  BtsTower(id: 'BTS-089', siteId: 'ML-SHN-089', name: 'BTS Tual', technology: '4G', location: const Coordinates(latitude: -5.6611, longitude: 132.7386), city: 'Tual', province: 'Maluku', status: 'operational', coverageRadiusM: 1000),
  BtsTower(id: 'BTS-090', siteId: 'PP-JPR-090', name: 'BTS Jayapura', technology: '4G', location: const Coordinates(latitude: -2.5916, longitude: 140.6690), city: 'Jayapura', province: 'Papua', status: 'operational', coverageRadiusM: 1200),
  BtsTower(id: 'BTS-091', siteId: 'PP-MRK-091', name: 'BTS Merauke', technology: '4G', location: const Coordinates(latitude: -8.4932, longitude: 140.3842), city: 'Merauke', province: 'Papua Selatan', status: 'operational', coverageRadiusM: 1000),
  BtsTower(id: 'BTS-092', siteId: 'PP-SOR-092', name: 'BTS Sorong', technology: '4G', location: const Coordinates(latitude: -0.8762, longitude: 131.2550), city: 'Sorong', province: 'Papua Barat', status: 'operational', coverageRadiusM: 1000),
  BtsTower(id: 'BTS-093', siteId: 'PP-TMK-093', name: 'BTS Timika', technology: '4G', location: const Coordinates(latitude: -4.5285, longitude: 136.8869), city: 'Timika', province: 'Papua Tengah', status: 'offline', coverageRadiusM: 1000),

  // ── Tambahan kota besar lainnya (7) ───────────────────────────────────────
  BtsTower(id: 'BTS-094', siteId: 'JB-CLT-094', name: 'BTS Cilegon Industri', technology: '4G', location: const Coordinates(latitude: -6.0089, longitude: 106.0119), city: 'Cilegon', province: 'Banten', status: 'operational', coverageRadiusM: 1000),
  BtsTower(id: 'BTS-095', siteId: 'JB-CBN-095', name: 'BTS Cibinong', technology: '4G', location: const Coordinates(latitude: -6.4750, longitude: 106.8250), city: 'Cibinong', province: 'Jawa Barat', status: 'operational', coverageRadiusM: 1000),
  BtsTower(id: 'BTS-096', siteId: 'JB-CRT-096', name: 'BTS Citeureup', technology: '4G', location: const Coordinates(latitude: -6.5333, longitude: 106.8667), city: 'Bogor', province: 'Jawa Barat', status: 'maintenance', coverageRadiusM: 1000),
  BtsTower(id: 'BTS-097', siteId: 'JB-CGR-097', name: 'BTS Cigombong', technology: '4G', location: const Coordinates(latitude: -6.7333, longitude: 106.7167), city: 'Bogor', province: 'Jawa Barat', status: 'operational', coverageRadiusM: 1000),
  BtsTower(id: 'BTS-098', siteId: 'JB-CRP-098', name: 'BTS Cipanas', technology: '4G', location: const Coordinates(latitude: -6.7167, longitude: 106.9833), city: 'Cianjur', province: 'Jawa Barat', status: 'operational', coverageRadiusM: 1000),
  BtsTower(id: 'BTS-099', siteId: 'JB-PND-099', name: 'BTS Pandeglang', technology: '4G', location: const Coordinates(latitude: -6.3125, longitude: 106.1078), city: 'Pandeglang', province: 'Banten', status: 'operational', coverageRadiusM: 1000),
  BtsTower(id: 'BTS-100', siteId: 'JB-LBG-100', name: 'BTS Lebak', technology: '4G', location: const Coordinates(latitude: -6.5667, longitude: 106.0667), city: 'Rangkasbitung', province: 'Banten', status: 'degraded', coverageRadiusM: 1000),
];
