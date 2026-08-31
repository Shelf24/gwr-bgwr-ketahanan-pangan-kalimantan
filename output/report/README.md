# Output & Report

Folder ini berisi hasil keluaran dari pipeline analisis (`scripts/01–03`):

| Berkas | Deskripsi |
|---|---|
| `model_ols_baseline.rds` | Model regresi linear berganda (baseline/global) |
| `model_gwr.rds` | Hasil estimasi GWR: koefisien per lokasi, matriks pembobot, bandwidth optimum, R² |
| `model_bgwr_all_r.rds` | Hasil estimasi BGWR untuk tiap nilai hyperparameter r (8, 15, 25, 35) |
| `gwr_bandwidth_optimum.csv` | Bandwidth optimum tiap lokasi (kriteria Cross Validation) |
| `r2_comparison.csv` | Tabel perbandingan R² antar model (GWR vs BGWR r=8/15/25/35) |

## Ringkasan Hasil

| Model | R² (%) |
|---|---|
| GWR | 61,5397 |
| BGWR (r = 8) | 71,0870 |
| BGWR (r = 15) | 71,3145 |
| BGWR (r = 25) | 71,3611 |
| **BGWR (r = 35)** | **71,4069** |

**Model terbaik: BGWR (r = 35)** — R² tertinggi dan menghasilkan 11 kelompok wilayah berdasarkan variabel signifikan (vs 5 kelompok pada GWR), menunjukkan kemampuan lebih baik dalam menangkap variasi spasial ketahanan pangan antar kabupaten/kota di Kalimantan.

Lihat [`../maps/`](../maps/) untuk visualisasi peta hasil, dan [README utama](../../README.md) untuk ringkasan lengkap proyek.
