BEGIN TRANSACTION ISOLATION LEVEL SERIALIZABLE;

DO $$
DECLARE
    v_id_pengaduan TEXT := 'PGDN9999999XYA'; -- ID pengaduan (sementara manual)
    v_nik TEXT := '3903627716000040';        -- NIK warga pelapor
    v_kategori TEXT := 'Sarana dan Prasarana';
    v_isi TEXT := 'Jalan rusak di RW 03.';
    v_status TEXT := 'menunggu'; -- default

    v_nik_exists BOOLEAN;
BEGIN
    -- 1. Validasi NIK
    SELECT EXISTS (SELECT 1 FROM warga WHERE nik = v_nik) INTO v_nik_exists;
    IF NOT v_nik_exists THEN
        RAISE EXCEPTION 'NIK % tidak ditemukan di sistem.', v_nik;
    END IF;

    -- 2. INSERT ke pengaduan
    INSERT INTO pengaduan (
        id_pengaduan, tanggal_pengaduan, kategori, isi_pengaduan, status, warga_nik
    ) VALUES (
        v_id_pengaduan, CURRENT_DATE, v_kategori, v_isi, v_status, v_nik
    );

    RAISE NOTICE 'Pengaduan % oleh warga % berhasil disimpan.', v_id_pengaduan, v_nik;

EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE 'Error: %, transaksi dibatalkan.', SQLERRM;
END $$;

COMMIT;
