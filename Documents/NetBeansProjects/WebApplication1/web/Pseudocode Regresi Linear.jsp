 1  PROSEDUR RegresiLinear(DataPenjualan, Horizon)

 2      Kelompokkan DataPenjualan menjadi total pendapatan per bulan
 3      Seri = pendapatan bulanan berurutan dari bulan awal sampai bulan akhir
 4      Bulan tanpa transaksi diisi 0
 5      n = jumlah bulan pada Seri

 6      Split = lantai(n * 0,8)
 7      DataLatih = bulan 1 sampai Split
 8      DataUji = bulan Split+1 sampai n
 9      m = jumlah DataLatih

10      UNTUK i = 1 SAMPAI Split:
11          x[i] = i
12          y[i] = Seri[i]
13      SELESAI

14      mx = rata-rata x
15      my = rata-rata y
16      sxx = jumlah (x - mx)^2
17      sxy = jumlah (x - mx) * (y - my)

18      Slope = sxy / sxx
19      Intercept = my - Slope * mx

20      FUNGSI Prediksi(x):
21          KEMBALIKAN Intercept + Slope * x
22      SELESAI

23      SSE = jumlah (y - Prediksi(x))^2 pada DataLatih
24      Sresid = akar(SSE / maksimum(m - 2, 1))

25      UNTUK setiap bulan i pada DataUji:
26          Error = Seri[i] - Prediksi(i)
27          AbsSum = AbsSum + |Error|
28          SqSum = SqSum + Error^2
29          SSTot = SSTot + (Seri[i] - rata-rata DataUji)^2
30          JIKA Seri[i] != 0:
31              ApeSum = ApeSum + |Error / Seri[i]|
32              nApe = nApe + 1
33          AKHIR JIKA
34      SELESAI

35      MAE = AbsSum / jumlah DataUji
36      RMSE = akar(SqSum / jumlah DataUji)
37      JIKA SSTot > 0: R2 = 1 - SqSum / SSTot
38      JIKA nApe > 0: MAPE = (ApeSum / nApe) * 100

39      JIKA MAPE < 10: Interpretasi = Sangat akurat
40      JIKA TIDAK JIKA MAPE <= 20: Interpretasi = Baik
41      JIKA TIDAK JIKA MAPE <= 50: Interpretasi = Cukup
42      JIKA TIDAK: Interpretasi = Buruk

43      UNTUK k = 1 SAMPAI Horizon:
44          x = n + k
45          Hasil[k] = maksimum(0, Prediksi(x))
46          SD = Sresid * akar(1 + 1/m + (x - mx)^2 / sxx)
47          BatasBawah[k] = maksimum(0, Hasil[k] - 1,28 * SD)
48          BatasAtas[k] = Hasil[k] + 1,28 * SD
49      SELESAI

50      Total = jumlah semua Hasil
51      RataRata = Total / Horizon
52      Basis = rata-rata 6 bulan terakhir pada Seri
53      JIKA Basis > 0: Perubahan = (RataRata - Basis) / Basis * 100

54      Kumulatif = 0
55      UNTUK k = 1 SAMPAI Horizon:
56          Kumulatif = Kumulatif + Hasil[k]
57          JIKA k = 1: Keterangan = Tetap
58          JIKA TIDAK JIKA Hasil[k] > Hasil[k-1]: Keterangan = Naik
59          JIKA TIDAK JIKA Hasil[k] < Hasil[k-1]: Keterangan = Turun
60          JIKA TIDAK: Keterangan = Tetap
61      SELESAI

62      KEMBALIKAN Hasil, BatasBawah, BatasAtas, Total, RataRata,
63                 Perubahan, MAE, RMSE, MAPE, R2, Interpretasi
64  SELESAI