"""Verifikasi independen rumus penilaian.

Skor dihitung ulang dari data mentah di database uji (jawaban dan kunci) memakai rumus
yang didokumentasikan pada 02_ANALISIS_ALGORITMA_PSIKOTES.md, lalu dibandingkan dengan
keluaran GET /api/laporan/siswa/{id}/semua-nilai milik aplikasi.
"""
import datetime
import json
import subprocess
import sys
import urllib.request
from collections import defaultdict

DB = "talenta_muda_skripsi_uji"
BASE = "http://127.0.0.1:8765"
OUT = sys.argv[1]


def sql(q):
    r = subprocess.run(["mysql", "-h127.0.0.1", "-uroot", DB, "-N", "-B", "-e", q],
                       capture_output=True, text=True, check=True)
    return [line.split("\t") for line in r.stdout.rstrip("\n").split("\n") if line]


def nz(v):
    return "" if v in (None, "NULL") else v


def pg_benar(sid, kode):
    rows = sql(f"SELECT p.jawaban, d.jawaban FROM pg_siswa p JOIN detail_ujian d ON d.id=p.detail_ujian_id "
               f"WHERE p.siswa_id={sid} AND p.kode='{kode}'")
    return sum(1 for j, k in rows if nz(j).lower() == nz(k).lower())


def visual_benar(sid):
    rows = sql(f"SELECT v.jawaban_1, v.jawaban_2, d.jawaban_1, d.jawaban_2 FROM visual_siswa v "
               f"JOIN detail_visual d ON d.id=v.detail_visual_id WHERE v.siswa_id={sid} AND v.kode='part1_2'")
    n = 0
    for j1, j2, k1, k2 in rows:
        kunci = {nz(k1).lower(), nz(k2).lower()}
        if nz(j1).lower() in kunci and nz(j2).lower() in kunci:
            n += 1
    return n


def essay_total(sid, kode):
    rows = sql(f"SELECT e.jawaban, d.id, d.type_kunci_jawaban FROM essay_siswa e JOIN detail_essay d "
               f"ON d.id=e.detail_ujian_id WHERE e.siswa_id={sid} AND e.kode='{kode}'")
    total = 0
    for jaw, did, tipe in rows:
        jaw = nz(jaw)
        kunci = sql(f"SELECT jawaban, nilai FROM jawaban_essays WHERE detail_essay_id={did}")
        if tipe == "text":
            cocok = [int(n) for k, n in kunci if jaw and jaw.lower() in nz(k).lower()]
        else:
            cocok = [int(n) for k, n in kunci if jaw and nz(k).strip().lower() == jaw.strip().lower()]
        total += max(cocok) if cocok else 0
    return total


def umur_carbon(tgl, today):
    b = datetime.date.fromisoformat(tgl)
    months = (today.year - b.year) * 12 + (today.month - b.month) - (1 if today.day < b.day else 0)
    return months // 12 + (months % 12) / 12


NORMA = sql("SELECT total_raw_score, usia_dari_tahun, usia_dari_bulan, usia_sampai_tahun, usia_sampai_bulan, nilai FROM skor_kalenders ORDER BY id")
KLAS = sql("SELECT iq_min, IFNULL(iq_max,'NULL'), klasifikasi FROM klasifikasi_iqs ORDER BY id")


def u(v):
    """Meniru CONVERT(v, UNSIGNED) MySQL: ambil digit di awal, selain itu 0."""
    d = ""
    for ch in str(v).strip():
        if ch.isdigit():
            d += ch
        else:
            break
    return int(d) if d else 0


def iq(raw, umur):
    for r, dt, db, st, sb, nilai in NORMA:
        if u(r) == raw and str(r).strip() == str(raw) and u(dt) + u(db) / 12 <= umur <= u(st) + u(sb) / 12:
            return nilai
    return None


def klasifikasi(nilai):
    v = int(nilai or 0)
    for mn, mx, k in KLAS:
        if int(mn) <= v and (mx == "NULL" or v <= int(mx)):
            return k
    return None


FACET_SKOR = {"pos": {"STS": 0, "TS": 1, "N": 2, "S": 3, "SS": 4}}
SKALA_SKOR = {"pos": {"STS": 5, "TS": 4, "N": 3, "S": 2, "SS": 1}}


def facet_skor(jaw, item):
    if item == "pos":
        return FACET_SKOR["pos"].get(jaw, 0)
    return {"STS": 4, "TS": 3, "N": 2, "S": 1, "SS": 0}.get(jaw, 0)


def domain_totals(sid):
    rows = sql(f"SELECT dm.deskripsi, djk.kode, dk.item FROM kuesioner_siswa ks "
               f"JOIN detail_kuisoner dk ON dk.id=ks.detail_kuisoner "
               f"JOIN detail_jawaban_kuesioner djk ON djk.id=ks.detail_jawaban_kuesioner_id "
               f"JOIN detail_kuisoner_facets dkf ON dkf.detail_kuisoner_id=ks.detail_kuisoner "
               f"JOIN domain_facets df ON df.kode_facet=dkf.kode_facet JOIN domains dm ON dm.id=df.domain_id "
               f"WHERE ks.siswa_id={sid} AND ks.kode='part5_1'")
    tot = defaultdict(int)
    for dom, jaw, item in rows:
        tot[dom] += facet_skor(jaw, item)
    return dict(tot)


def skala_totals(sid, kode):
    rows = sql(f"SELECT dks.kode_sekala, djk.kode, dk.item, IFNULL(dk.jawaban,'') FROM kuesioner_siswa ks "
               f"JOIN detail_kuisoner dk ON dk.id=ks.detail_kuisoner "
               f"JOIN detail_jawaban_kuesioner djk ON djk.id=ks.detail_jawaban_kuesioner_id "
               f"JOIN detail_kuisoner_sekalas dks ON dks.detail_kuisoner_id=ks.detail_kuisoner "
               f"JOIN sekalas s ON s.kode=dks.kode_sekala WHERE ks.siswa_id={sid} AND ks.kode='{kode}'")
    tot = defaultdict(lambda: [0, 0])
    for sk, jaw, item, kunci in rows:
        kunci = kunci.replace(" ", "")
        if kunci:
            s = 1 if kunci == jaw else 0
        elif item == "pos":
            s = SKALA_SKOR["pos"].get(jaw, 0)
        else:
            s = {"STS": 1, "TS": 2, "N": 3, "S": 4, "SS": 5}.get(jaw, 0)
        tot[sk][0] += s
        tot[sk][1] += 1
    return {k: tuple(v) for k, v in tot.items()}


today = datetime.date.today()
hasil = []
for sid, nis, nama, tgl in sql("SELECT id, nis, nama_siswa, tanggal_lahir FROM siswa WHERE nis LIKE 'SAMPEL-%' ORDER BY nis"):
    api = json.load(urllib.request.urlopen(f"{BASE}/api/laporan/siswa/{sid}/semua-nilai", timeout=60))
    raw = pg_benar(sid, "part1_1") + visual_benar(sid) + pg_benar(sid, "part1_3") + pg_benar(sid, "part1_4")
    um = umur_carbon(tgl, today)
    iq_ind = iq(raw, um)
    klas_ind = klasifikasi(iq_ind)
    sim = essay_total(sid, "part4")
    ar = essay_total(sid, "part3")
    dom_ind = domain_totals(sid)
    dom_api = {f["domain"]: f["totalScore"] for f in api["parts"]["part5_1"]["facet"]}
    dom_ind = {d: dom_ind.get(d, 0) for d in dom_api}  # domain tanpa jawaban bernilai 0
    sk = {}
    for kode in ("part5_2", "part5_3"):
        ind = skala_totals(sid, kode)
        apis = {a["kode_sekala"]: (a["total_score"], a["count"]) for a in api["parts"][kode]["sekala"]["average_scores"]}
        sk[kode] = {"independen": ind, "api": apis, "sama": ind == apis}
    n = api["nilai"]
    cek = {
        "cfit_raw": (raw, n["tscore"]),
        "skor_iq": (iq_ind or "-", n["skor_iq"]),
        "kualifikasi": (klas_ind if iq_ind else "-", n["kualifikasi"]),
        "part1_3": (pg_benar(sid, "part1_3"), n["artd"]),
        "part4_sim": (sim, n["sim"]),
        "part3": (ar, api["parts"]["part3"]["nilai"]),
        "domain_5_1": (dom_ind, dom_api),
        "skala_5_2": (sk["part5_2"]["independen"], sk["part5_2"]["api"]),
        "skala_5_3": (sk["part5_3"]["independen"], sk["part5_3"]["api"]),
    }
    sama = {k: str(a) == str(b) if not isinstance(a, dict) else a == b for k, (a, b) in cek.items()}
    hasil.append({"siswa_id": sid, "nis": nis, "umur": round(um, 3), "cek": {k: {"independen": a, "aplikasi": b, "sama": sama[k]} for k, (a, b) in cek.items()}})
    print(nis, f"umur={um:.2f}", f"raw={raw}/{n['tscore']}", f"IQ={iq_ind}/{n['skor_iq']}", f"klas={klas_ind}/{n['kualifikasi']}",
          f"sim={sim}/{n['sim']}", f"p3={ar}/{api['parts']['part3']['nilai']}", "semua_sama=" + str(all(sama.values())),
          [k for k, v in sama.items() if not v])

json.dump({"dijalankan": datetime.datetime.now().isoformat(timespec="seconds"), "tanggal_acuan_umur": today.isoformat(), "hasil": hasil},
          open(OUT, "w"), ensure_ascii=False, indent=1, default=str)
