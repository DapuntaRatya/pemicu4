BEGIN TRANSACTION ISOLATION LEVEL SERIALIZABLE;

DO $$
DECLARE
    v_nik TEXT := '3920263809000015';
    v_staff TEXT := 'STAFF16GAPPSAGEL';
    v_jenis TEXT := 'JNSRT000012BVSFF';
    v_permohonan TEXT := 'PRMH999999998XRA'; -- untuk sementara manual
    v_dokumen TEXT := 'DCMNT99999998XYA'; -- untuk sementara manual

    v_nik_exists BOOLEAN;
    v_status_menunggu INTEGER;
    v_jenis_exists BOOLEAN;
    v_staff_exists BOOLEAN;
BEGIN
    -- 1. Validasi NIK
    SELECT EXISTS (SELECT 1 FROM warga WHERE nik = v_nik) INTO v_nik_exists;
    IF NOT v_nik_exists THEN
        RAISE EXCEPTION 'NIK % tidak ditemukan', v_nik;
    END IF;

    -- 2. Cek tidak ada permohonan status 'menunggu'
    SELECT COUNT(*) INTO v_status_menunggu
    FROM permohonan_surat
    WHERE warga_nik = v_nik AND status = 'menunggu';

    IF v_status_menunggu > 0 THEN
        RAISE EXCEPTION 'Masih ada permohonan status menunggu untuk %', v_nik;
    END IF;

    -- 3. Validasi jenis surat
    SELECT EXISTS (SELECT 1 FROM jenis_surat WHERE id_jenis = v_jenis) INTO v_jenis_exists;
    IF NOT v_jenis_exists THEN
        RAISE EXCEPTION 'Jenis surat % tidak ditemukan', v_jenis;
    END IF;

    -- 4. Validasi staff
    SELECT EXISTS (SELECT 1 FROM staff WHERE id_staff = v_staff) INTO v_staff_exists;
    IF NOT v_staff_exists THEN
        RAISE EXCEPTION 'Staff % tidak ditemukan', v_staff;
    END IF;

    -- 5. INSERT ke permohonan_surat
    INSERT INTO permohonan_surat (
        id_permohonan, tanggal_pengajuan, status, keterangan,
        warga_nik, staff_id_staff, jenis_surat_id_jenis
    ) VALUES (
        v_permohonan, CURRENT_DATE, 'menunggu', 
        'Perpanjangan bla bla bla',
        v_nik, v_staff, v_jenis
    );

    -- 6. INSERT dokumen
    INSERT INTO dokumen_persyaratan (
        id_dokumen, jenis_dokumen, url_file, permohonan_surat_id_permohonan
    ) VALUES (
        v_dokumen, 'KTP', 
        'https://12cdn.slemankab.go.id/data/request?id=dummy-data-real.png', 
        v_permohonan
    );

    RAISE NOTICE 'Transaksi berhasil: permohonan % oleh warga % berhasil disimpan.', v_permohonan, v_nik;

EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE 'Error: %, transaksi dibatalkan.', SQLERRM;
    -- DO block akan rollback otomatis, tidak perlu COMMIT/ROLLBACK manual
END $$;

COMMIT;
