#!/usr/bin/env python3
"""Contoh program sederhana Python 3 di EduOS (offline)."""


def main() -> None:
    nama = input("Masukkan nama Anda: ").strip() or "Mahasiswa"
    daftar_nilai = [80, 85, 90]
    rata_rata = sum(daftar_nilai) / len(daftar_nilai)
    print(f"Halo, {nama}! Contoh rata-rata nilai di Python 3: {rata_rata:.2f}")


if __name__ == "__main__":
    main()
