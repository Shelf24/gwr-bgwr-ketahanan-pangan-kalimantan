# Data

Dataset yang digunakan dalam analisis ini bersumber dari **Badan Pangan Nasional (Bapanas)** — data indeks ketahanan pangan tingkat kabupaten/kota, tahun 2024, mencakup 56 kabupaten/kota se-Pulau Kalimantan.

## Berkas

| Berkas | Deskripsi |
|---|---|
| `raw/food_security_kalimantan_2024.csv` | Data mentah: indeks ketahanan pangan (Y) + 8 variabel prediktor (X1–X8) + koordinat lokasi per kabupaten/kota |
| `raw/lokasi_pengamatan.csv` | Daftar 56 kabupaten/kota beserta indeks lokasi (i = 1–56) dan koordinat (longitude, latitude) |

> **Catatan:** letakkan file CSV hasil ekspor datamu di folder `raw/` ini dengan nama di atas (atau sesuaikan nama di `scripts/`). File data mentah sengaja tidak disertakan di draf ini — silakan ekspor ulang dari sumber Bapanas atau dari data skripsi aslimu, lalu commit ke folder ini.

## Kamus Variabel

| Kode | Variabel | Definisi | Satuan |
|---|---|---|---|
| Y | Indeks Ketahanan Pangan | Ukuran komposit dari beberapa indikator kondisi ketahanan pangan suatu wilayah | — |
| X1 | Persentase penduduk di bawah garis kemiskinan | Persentase penduduk dengan pengeluaran per kapita di bawah garis kemiskinan | % |
| X2 | Rumah tangga dengan proporsi pengeluaran pangan >65% | Persentase rumah tangga yang mengalokasikan >65% pengeluarannya untuk pangan | % |
| X3 | Rumah tangga tanpa akses listrik | Persentase rumah tangga tanpa akses sumber listrik | % |
| X4 | Rumah tangga tanpa akses air bersih | Persentase rumah tangga tanpa akses air minum layak | % |
| X5 | Rata-rata lama sekolah perempuan 15+ tahun | Rata-rata tahun pendidikan formal perempuan usia 15 tahun ke atas | Tahun |
| X6 | Rasio penduduk per tenaga kesehatan terhadap kepadatan penduduk | Keterjangkauan layanan kesehatan | Rasio |
| X7 | Angka harapan hidup saat lahir | Rata-rata perkiraan lama hidup bayi baru lahir | Tahun |
| X8 | Persentase balita stunting | Persentase balita dengan tinggi badan di bawah standar pertumbuhan | % |
| longitude / latitude | Koordinat kabupaten/kota | Digunakan untuk menghitung jarak Euclidean & bobot spasial | Derajat |
