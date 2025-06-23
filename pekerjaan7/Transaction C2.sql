BEGIN TRANSACTION ISOLATION LEVEL SERIALIZABLE;

DO $$
DECLARE
    v_id_tanggapan TEXT := 'TGPAN9999X123';
    v_id_pengaduan TEXT := 'PGDN9999999XYA';
    v_id_staff TEXT := 'STAFF16GAPPSAGEL';
    v_isi TEXT := 'Akan ditindaklanjuti pekan depan.';
    v_tanggal DATE := CURRENT_DATE;

    v_pengaduan_exists BOOLEAN;
    v_staff_exists BOOLEAN;
BEGIN
    -- 1. Validasi ID pengaduan
    SELECT EXISTS (
        SELECT 1 FROM pengaduan WHERE id_pengaduan = v_id_pengaduan
    ) INTO v_pengaduan_exists;

    IF NOT v_pengaduan_exists THEN
        RAISE EXCEPTION 'Pengaduan % tidak ditemukan.', v_id_pengaduan;
    END IF;

    -- 2. Validasi ID staff
    SELECT EXISTS (
        SELECT 1 FROM staff WHERE id_staff = v_id_staff
    ) INTO v_staff_exists;

    IF NOT v_staff_exists THEN
        RAISE EXCEPTION 'Staff % tidak ditemukan.', v_id_staff;
    END IF;

    -- 3. INSERT ke tanggapan_pengaduan
    INSERT INTO tanggapan_pengaduan (
        id_tanggapan, tanggal_tanggapan, isi_tanggapan,
        pengaduan_id_pengaduan, staff_id_staff
    ) VALUES (
        v_id_tanggapan, v_tanggal, v_isi,
        v_id_pengaduan, v_id_staff
    );

    -- 4. UPDATE status pengaduan
    UPDATE pengaduan
    SET status = 'diproses'
    WHERE id_pengaduan = v_id_pengaduan;

    RAISE NOTICE 'Tanggapan % berhasil disimpan. Status pengaduan % diubah menjadi diproses.',
        v_id_tanggapan, v_id_pengaduan;

EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE 'Error: %, transaksi dibatalkan.', SQLERRM;
END $$;

COMMIT;
