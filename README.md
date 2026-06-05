# Parallel Sentiment Analysis

Benchmark perbandingan pemrosesan **serial vs paralel (multiprocessing)** untuk klasifikasi sentimen menggunakan **TextBlob**.

Mata Kuliah: **Komputasi Paralel**

## Struktur Proyek

```
├── src/                  # Source code utama
│   ├── main.py           # Entry point benchmark
│   ├── dataset.py        # Generate & load dataset
│   ├── sentiment.py      # Klasifikasi sentimen (serial & paralel)
│   ├── benchmark.py      # Benchmark runner
│   ├── visualize.py      # Grafik perbandingan
│   └── webapp.py         # Flask web interface
├── tests/                # Unit & integration tests
├── data/                 # Dataset (gitignored)
├── output/               # Hasil benchmark (gitignored)
├── docs/                 # Dokumentasi tambahan
├── pyproject.toml        # Konfigurasi project Python
└── requirements.txt      # Dependencies
```

## Setup & Jalankan

```bash
pip install -r requirements.txt
python -m textblob.download_corpora
python -m src.main          # Benchmark CLI
python -m src.webapp        # Web interface
```

Atau jalankan `runproject.bat` (Windows).
