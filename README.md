# Movie Discovery App

Aplikasi Movie Discovery yang dibangun menggunakan Flutter sebagai bagian dari Mobile Developer Technical Study Case. Aplikasi ini menampilkan daftar film, fitur pencarian, detail film, dan fitur favorit yang disimpan secara lokal.

## 1. Cara Menjalankan Aplikasi

Untuk menjalankan aplikasi ini di environment lokal Anda, pastikan Anda telah menginstal **Flutter SDK** versi terbaru.

1. Clone repositori ini atau ekstrak file proyek ke komputer Anda.
2. Buka terminal dan arahkan ke direktori root proyek (/ternak klip).
3. Jalankan perintah untuk mengunduh semua dependensi:
   ``bash
   flutter pub get
   ``
4. Sambungkan emulator atau perangkat fisik (Android/iOS).
5. Jalankan aplikasi dengan perintah:
   ``bash
   flutter run
   ``

## 2. Penjelasan Arsitektur yang Dipilih dan Alasannya

Aplikasi ini menggunakan **Clean Architecture**. Konsep ini membagi aplikasi menjadi tiga lapisan utama:
*   **Domain Layer:** Berisi *business logic* inti (Entities dan Repositories interface). Lapisan ini sepenuhnya independen dari Flutter dan package pihak ketiga.
*   **Data Layer:** Bertanggung jawab untuk mengambil dan mengelola data (Implementation of Repositories, Data Sources, dan Models). Di sini terjadi parsing JSON lokal dan interaksi dengan shared_preferences.
*   **Presentation Layer:** Menangani UI dan State Management (Widgets, Screens, dan Providers).

**Alasan Pemilihan:**
Pendekatan ini memberikan **Separation of Concerns (Pemisahan Tanggung Jawab)** yang sangat baik. Apabila di masa depan sumber data diubah), layer Presentation dan Domain sama sekali tidak perlu diubah, cukup memodifikasi layer Data. Arsitektur ini juga membuat kode sangat mudah dan solid untuk dilakukan *Unit Testing*.

## 3. State Management yang Dipilih dan Alasannya

Aplikasi ini menggunakan **Riverpod** (lutter_riverpod).

**Alasan Pemilihan:**
1.  **Compile-safe & Bebas dari Context:** Riverpod tidak bergantung pada Build-Context Flutter, sehingga menghindari error *ProviderNotFoundException* yang sering terjadi di Provider lawas.
2.  **Handling Async Pattern yang Baik:** Riverpod memiliki AsyncValue (memaksa UI menghandle state loading, data, dan error), yang sangat berguna untuk fitur asynchronous seperti mengambil list film, pencarian, dan favorit.
3.  **Skalabilitas & Modularitas:** Mudah memisahkan logika pencarian (search text state) dengan provider *debounce*, dan state dari list array untuk simulasi *lazy loading/pagination*.

## 4. Keterbatasan atau Trade-Off yang Disadari

*   **Simulasi Pagination di Memory:** Karena menggunakan data lokal berbasis file JSON yang diload secara penuh menggunakan 
ootBundle.loadString, fitur *infinite scrolling* / *pagination* hanya berupa simulasi pemotongan array di memory (Client-side). Di skenario nyata, *pagination* harus melalui *limit* dan *offset* kueri ke Backend/Database secara bertahap.
*   **Penyimpanan Favorit Terbatas:** Penyimpanan status Favorit saat ini hanya menyimpan List dari ID film menggunakan Shared Preferences. Jika data berkembang besar, lebih optimal menggunakan database lokal seperti *SQLite/sqflite* atau *Isar* agar relasi pencarian dan performa filter lebih tinggi.
*   **Pencarian Sederhana:** Pencarian (*Search text*) menggunakan filter string.contains() lokal yang bersifat sederhana. Di production, disarankan menggunakan *Full-Text Search Engine* pada database atau endpoint.

## 5. Perkiraan Waktu yang Dihabiskan

Secara keseluruhan, pengerjaan *study case* ini diperkirakan menghabiskan waktu sekitar **4 - 6 Jam**. Fokus waktu terdistribusi pada merancang kerangka arsitektur yang rapi, melakukan *mapping state management* agar interaksi *lazy load* dan *search debounce* berjalan mulus, serta mendesain *Cinematic Premium UI* berbasis *Sliver*.

## 6. Penggunaan AI Tools

Aplikasi ini dibangun dengan bantuan asisten **AI (GitHub Copilot / ChatGPT / Gemini)**. Penggunaan spesifik AI dalam *case* ini adalah:
1.  **Membuat Data JSON (Mock Data):** AI digunakan untuk meng-generate kumpulan data film (movies.json) sebanyak 40+ entri beserta URL poster, overview, dan genre yang sesuai, agar memiliki tampilan dummy yang bagus tanpa harus mem-parsing API riil secara manual.
2.  **Membangun Entities dan Data Modelling:** AI membantu mengonversi respons *mock data* (JSON) yang telah ia buat dengan menuliskan sintaks kode berulang secara cepat (seperti konversi kelas MovieModel khusus metode romJson dan 	oJson, dan pemetaan menjadi *Domain Entity* murni).

---
*Developed as a Technical Study Case*
