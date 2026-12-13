#include <iostream>
#include <vector>

int main() {
    int jumlah = 0;
    std::cout << "Masukkan jumlah nilai: ";
    std::cin >> jumlah;

    if (jumlah <= 0) {
        std::cout << "Jumlah nilai harus lebih dari 0." << std::endl;
        return 1;
    }

    std::vector<double> nilai(jumlah);

    // 1. Baca input nilai ke dalam std::vector
    for (int i = 0; i < jumlah; ++i) {
        std::cout << "Nilai ke-" << (i + 1) << ": ";
        std::cin >> nilai[i];
    }

    // 2. TODO: Hitung total seluruh nilai menggunakan perulangan
    double total = 0.0;
    for (double x : nilai) {
        total += x;
    }

    // 3. TODO: Hitung rata-rata dari total dan jumlah
    double rata_rata = total / jumlah;

    // 4. Tampilkan daftar nilai dan hasil rata-rata
    std::cout << "\nDaftar nilai:";
    for (double x : nilai) {
        std::cout << " " << x;
    }
    std::cout << "\nRata-rata nilai: " << rata_rata << std::endl;

    return 0;
}
