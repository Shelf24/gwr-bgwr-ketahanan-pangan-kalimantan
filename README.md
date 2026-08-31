# Memetakan Ketahanan Pangan Kalimantan: GWR vs Bayesian GWR

**Studi kasus spatial statistics** untuk mengukur indeks ketahanan pangan di 56 kabupaten/kota se-Pulau Kalimantan, mengidentifikasi faktor-faktor yang memengaruhinya secara lokal, dan membandingkan performa model **Geographically Weighted Regression (GWR)** dengan **Bayesian Geographically Weighted Regression (BGWR)**.

> Diadaptasi dari skripsi S1 Statistika: *"Perbandingan Pemodelan GWR dan BGWR pada Data Indeks Ketahanan Pangan Pulau Kalimantan"* — seluruh estimasi parameter (GWR & BGWR/Gibbs Sampling) diimplementasikan **manual dari nol** menggunakan aljabar matriks di R, bukan memanggil package siap pakai.

![Peta persebaran indeks ketahanan pangan Kalimantan](output/maps/fig1_fsi_distribution.jpg)

---

## 📌 Ringkasan

Ketahanan pangan di Indonesia bervariasi antar wilayah, dan regresi biasa tidak bisa menangkap perbedaan pengaruh suatu faktor dari satu daerah ke daerah lain. Proyek ini menjawab pertanyaan: **faktor apa yang paling memengaruhi ketahanan pangan di tiap kabupaten/kota Kalimantan, dan apakah pengaruhnya seragam atau berbeda-beda secara spasial?**

**Hasil utama:**
- Model **BGWR (r = 35)** adalah model terbaik dengan **R² = 71,41%**, mengungguli GWR konvensional (R² = 61,54%).
- BGWR menghasilkan **11 kelompok wilayah** berdasarkan kombinasi faktor signifikan yang berbeda-beda, dibanding GWR yang hanya menghasilkan **5 kelompok** — menunjukkan BGWR lebih mampu menangkap heterogenitas spasial.
- 5 kabupaten (Melawi, Lamandau, Gunung Mas, Murung Raya, Mahakam Ulu) — seluruhnya di kawasan pedalaman — berkategori rentan pangan, paling dipengaruhi oleh kemiskinan, akses air bersih, dan rasio tenaga kesehatan.

---

## 🎯 Tujuan Analisis

1. Mengukur indeks ketahanan pangan di setiap kabupaten/kota se-Pulau Kalimantan (2024).
2. Mengidentifikasi faktor sosio-ekonomi & kesehatan yang memengaruhi ketahanan pangan.
3. Membandingkan performa model GWR vs BGWR dalam menangkap variasi pengaruh antar lokasi.

---

## 🗂️ Data

| | |
|---|---|
| **Sumber** | Badan Pangan Nasional (data sekunder) |
| **Cakupan** | 56 kabupaten/kota se-Pulau Kalimantan |
| **Tahun** | 2024 |
| **Variabel respon (Y)** | Indeks Ketahanan Pangan |
| **Variabel prediktor** | 8 variabel sosio-ekonomi & kesehatan (lihat tabel di bawah) |
| **Koordinat lokasi** | Longitude & latitude tiap kabupaten/kota (Google Maps) |

| Kode | Variabel | Satuan |
|---|---|---|
| X1 | Persentase penduduk di bawah garis kemiskinan | % |
| X2 | Rumah tangga dengan pengeluaran pangan >65% dari total pengeluaran | % |
| X3 | Rumah tangga tanpa akses listrik | % |
| X4 | Rumah tangga tanpa akses air bersih | % |
| X5 | Rata-rata lama sekolah perempuan usia 15+ tahun | Tahun |
| X6 | Rasio penduduk per tenaga kesehatan terhadap kepadatan penduduk | Rasio |
| X7 | Angka harapan hidup saat lahir | Tahun |
| X8 | Persentase balita stunting | % |

| Kode | Lokasi |
| --- | --- |
| 1 | Sambas |
| 2 | Mempawah |
| 3 | Sanggau |
| 4 | Ketapang |
| 5 | Sintang |
| 6 | Kapuas Hulu |
| 7 | Bengkayang |
| 8 | Landak |
| 9 | Sekadau |
| 10 | Melawi |
| 11 | Kayong Utara |
| 12 | Kubu Raya |
| 13 | Kota Pontianak |
| 14 | Kota Singkawang |
| 15 | Kotawaringin Barat |
| 16 | Kotawaringin Timur |
| 17 | Kapuas |
| 18 | Barito Selatan |
| 19 | Barito Utara |
| 20 | Katingan |
| 21 | Seruyan |
| 22 | Sukamara |
| 23 | Lamandau |
| 24 | Gunung Mas |
| 25 | Pulang Pisau |
| 26 | Murung Raya |
| 27 | Barito Timur |
| 28 | Kota Palangkaraya |
| 29 | Tanah Laut |
| 30 | Kotabaru |
| 31 | Banjar |
| 32 | Barito Kuala |
| 33 | Tapin |
| 34 | Hulu Sungai Selatan |
| 35 | Hulu Sungai Tengah |
| 36 | Hulu Sungai Utara |
| 37 | Tabalong |
| 38 | Tanah Bumbu |
| 39 | Balangan |
| 40 | Kota Banjarmasin |
| 41 | Kota Banjarbaru |
| 42 | Paser |
| 43 | Kutai Kartanegara |
| 44 | Berau |
| 45 | Kutai Barat |
| 46 | Kutai Timur |
| 47 | Penajam Paser Utara |
| 48 | Mahakam Ulu |
| 49 | Kota Balikpapan |
| 50 | Kota Samarinda |
| 51 | Kota Bontang |
| 52 | Bulungan |
| 53 | Malinau |
| 54 | Nunukan |
| 55 | Tana Tidung |
| 56 | Kota Tarakan |

Dataset mentah ada di [`data/`](data/).

---

## 🔬 Metodologi

Alur analisis mengikuti diagram berikut: statistik deskriptif → deteksi multikolinearitas (VIF) → regresi linear berganda sebagai baseline → uji heterogenitas spasial → **GWR** (estimasi Weighted Least Squares dengan kernel adaptive Gaussian, bandwidth optimum via Cross Validation) → **BGWR** (estimasi Bayesian via Gibbs Sampling, diuji pada beberapa nilai hyperparameter r = 8, 15, 25, 35) → pemilihan model terbaik berdasarkan R² → interpretasi & pemetaan.

**GWR** menghitung ulang koefisien regresi untuk tiap lokasi berdasarkan bobot geografis — lokasi yang berdekatan saling memengaruhi lebih kuat. **BGWR** memperkuat pendekatan ini dengan kerangka Bayesian, mengombinasikan data dengan informasi prior lewat Gibbs Sampling untuk menghasilkan parameter yang lebih *robust* sekaligus tetap menangkap heterogenitas lokal.

Seluruh proses estimasi (WLS untuk GWR, Gibbs Sampling untuk BGWR) diimplementasikan manual menggunakan operasi matriks di R — lihat [`scripts/`](scripts/) untuk kode lengkapnya.

---

## 📊 Hasil

### Perbandingan Model

| Model | R² (%) |
|---|---|
| GWR | 61,5397 |
| BGWR (r = 8) | 71,0870 |
| BGWR (r = 15) | 71,3145 |
| BGWR (r = 25) | 71,3611 |
| **BGWR (r = 35)** | **71,4069** |

BGWR dengan r = 35 dipilih sebagai model terbaik karena memiliki R² tertinggi, sekaligus menghasilkan lebih banyak kelompok wilayah (11 vs 5) berdasarkan kombinasi variabel signifikan — indikasi kemampuannya menangkap variasi spasial yang lebih baik.

### Peta Hasil

| Persebaran Indeks Ketahanan Pangan | Kelompok Wilayah Berdasarkan Faktor Signifikan (BGWR) |
|---|---|
| ![Peta 1](output/maps/fig1_fsi_distribution.jpg) | ![Peta 2](output/maps/fig2_bgwr_variable_groups.jpg) |

**Insight:**
- Wilayah dengan indeks tertinggi: **Kota Balikpapan (91,23)**. Terendah: **Kabupaten Murung Raya (51,29)**. Rata-rata Kalimantan: 75,97 (SD 9,86).
- 5 kabupaten berkategori rentan pangan — Melawi, Lamandau, Gunung Mas, Murung Raya, Mahakam Ulu — paling dipengaruhi oleh kemiskinan (X1), akses air bersih (X4), dan rasio tenaga kesehatan (X6).
- Contoh lokal — Kabupaten Melawi: faktor yang signifikan justru akses air bersih dan rasio tenaga kesehatan, berbeda dari pola dominan Kalimantan secara umum. Ini adalah inti kekuatan GWR/BGWR: model lokal, bukan model tunggal untuk semua wilayah.

Laporan hasil analisis lengkap (ringkas, bukan skripsi 100+ halaman) ada di [`output/report/`](output/report/).

---

## 🛠️ Tools

- **R** — seluruh pipeline analisis dan estimasi model
- `car` — uji multikolinearitas (VIF)
- Aljabar matriks base R — estimasi parameter GWR (WLS) & BGWR (Gibbs Sampling), ditulis manual tanpa package GWR siap pakai
- QGIS / R (`sf`, `tmap`) — pembuatan peta tematik

## 📁 Struktur Repo

```
gwr-bgwr-ketahanan-pangan-kalimantan/
├── README.md                 ← kamu di sini
├── data/                     ← dataset & sumber data
├── notebooks/                ← eksplorasi data (EDA)
├── scripts/                  ← kode R final (deskriptif, GWR, BGWR)
├── output/
│   ├── maps/                 ← peta tematik hasil analisis
│   └── report/               ← ringkasan laporan hasil
└── requirements.txt / DESCRIPTION
```

## 👤 Kontak

**Raditya Arya Kosasih** — S1 Statistika
[LinkedIn](https://linkedin.com/in/raditya-arya-kosasih) · [Email](kosasihradityaarya@gmail.com)

*Proyek ini diadaptasi dari skripsi untuk keperluan portofolio data analyst/data scientist.*
