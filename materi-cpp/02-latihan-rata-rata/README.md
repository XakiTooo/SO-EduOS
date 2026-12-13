# Latihan: Menghitung Rata-Rata Nilai Mahasiswa (`std::vector`)

## Tujuan
Melatih penggunaan:
- Input dari pengguna (`std::cin`)
- Perulangan (`for`)
- Kontainer dinamis (`std::vector<double>`) pada standar **C++17**

## Tugas
Lengkapi kode awal pada `main.cpp` agar:
1. Meminta pengguna memasukkan jumlah nilai `n` (`n > 0`).
2. Membaca `n` buah nilai bertipe `double` ke dalam `std::vector<double>`.
3. Menghitung jumlah total dan nilai rata-rata menggunakan perulangan.
4. Menampilkan seluruh nilai yang dimasukkan beserta rata-ratanya.

## Cara Kompilasi & Menjalankan
```bash
g++ -std=c++17 -Wall -Wextra main.cpp -o rata_rata
./rata_rata
```

## Contoh Keluaran yang Diharapkan
```text
Masukkan jumlah nilai: 4
Nilai ke-1: 80
Nilai ke-2: 85.5
Nilai ke-3: 90
Nilai ke-4: 74.5

Daftar nilai: 80 85.5 90 74.5
Rata-rata nilai: 82.5
```
