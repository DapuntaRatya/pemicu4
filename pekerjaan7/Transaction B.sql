BEGIN TRANSACTION ISOLATION LEVEL SERIALIZABLE;

DO $$
DECLARE
    v_nik TEXT := '3386825843000099';
    v_no_kk TEXT := 'KLRGA196157XBSOW';
    v_pekerjaan TEXT := NULL; -- bisa NULL
    v_pendidikan TEXT := NULL; -- bisa NULL

    v_nik_exists BOOLEAN;
    v_kk_exists BOOLEAN;
    v_pekerjaan_exists BOOLEAN;
    v_pendidikan_exists BOOLEAN;
BEGIN
    -- 1. Cek NIK belum digunakan
    SELECT EXISTS (SELECT 1 FROM warga WHERE nik = v_nik) INTO v_nik_exists;
    IF v_nik_exists THEN
        RAISE EXCEPTION 'NIK % sudah terdaftar.', v_nik;
    END IF;

    -- 2. Validasi no_kk keluarga
    SELECT EXISTS (SELECT 1 FROM keluarga WHERE no_kk = v_no_kk) INTO v_kk_exists;
    IF NOT v_kk_exists THEN
        RAISE EXCEPTION 'No KK % tidak ditemukan.', v_no_kk;
    END IF;

    -- 3. Validasi pekerjaan (jika tidak NULL)
    IF v_pekerjaan IS NOT NULL THEN
        SELECT EXISTS (SELECT 1 FROM pekerjaan WHERE id_pekerjaan = v_pekerjaan) INTO v_pekerjaan_exists;
        IF NOT v_pekerjaan_exists THEN
            RAISE EXCEPTION 'Pekerjaan % tidak ditemukan.', v_pekerjaan;
        END IF;
    END IF;

    -- 4. Validasi pendidikan (jika tidak NULL)
    IF v_pendidikan IS NOT NULL THEN
        SELECT EXISTS (SELECT 1 FROM pendidikan WHERE id_pendidikan = v_pendidikan) INTO v_pendidikan_exists;
        IF NOT v_pendidikan_exists THEN
            RAISE EXCEPTION 'Pendidikan % tidak ditemukan.', v_pendidikan;
        END IF;
    END IF;

    -- 5. INSERT ke warga
    INSERT INTO warga (
        nik, nama, jenis_kelamin, agama, tempat_lahir, tanggal_lahir, alamat,
        status_keluarga, status_perkawinan, keluarga_no_kk,
        pekerjaan_id_pekerjaan, pendidikan_id_pendidikan
    ) VALUES (
        v_nik, 'Ahmad Percobaan', 'L', 'Islam', 'Surabaya', '2025-01-01', 'Jl. Ujung Data',
        'Anak', 'Belum Kawin', v_no_kk,
        v_pekerjaan, v_pendidikan
    );

    RAISE NOTICE 'Transaksi berhasil: warga % berhasil ditambahkan.', v_nik;

EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE 'Error: %, transaksi dibatalkan.', SQLERRM;
END $$;

COMMIT;
