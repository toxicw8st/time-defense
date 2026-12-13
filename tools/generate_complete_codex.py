import html
import json
from pathlib import Path

SRC = Path(r"C:\Users\toxic\.gemini\antigravity\brain\7bd88dae-8e80-43a6-9995-dc80d9a10211\scratch\codex_data.json")
OUT = Path(r"c:\Users\toxic\time-defense\docs\TimeDefense-Complete-Codex.html")

CSS = """
:root{--bg:#090d15;--panel:#111826;--card:#151f30;--border:#2a3d5c;--gold:#ffcf56;--cyan:#5ae8ff;--purple:#be7bff;--green:#5ce69a;--red:#ff6b6b;--text:#eaf2fc;--muted:#98aecb}
*{box-sizing:border-box}
body{margin:0;background:var(--bg);color:var(--text);font-family:"Segoe UI",system-ui,sans-serif;font-size:13px;line-height:1.42}
header{position:sticky;top:0;z-index:20;background:rgba(9,13,21,.96);border-bottom:1px solid var(--border);padding:12px 18px;display:flex;flex-wrap:wrap;gap:10px;align-items:center;justify-content:space-between}
h1{margin:0;font-size:18px;color:var(--gold);letter-spacing:.4px}
.sub{font-size:12px;color:var(--muted)}
.controls{display:flex;flex-wrap:wrap;gap:6px;align-items:center}
.tab{background:#152033;color:var(--text);border:1px solid var(--border);border-radius:7px;padding:6px 11px;cursor:pointer;font-weight:600;font-size:12px}
.tab.active{background:#1d3554;border-color:var(--cyan);color:var(--cyan)}
input.search{background:#0e1522;color:var(--text);border:1px solid var(--border);border-radius:7px;padding:6px 10px;width:230px;font-size:12px}
main{max-width:1380px;margin:0 auto;padding:16px}
h2{margin:20px 0 10px;color:var(--cyan);font-size:16px;border-bottom:1px solid var(--border);padding-bottom:5px}
.grid-aliens{display:grid;grid-template-columns:repeat(auto-fill,minmax(320px,1fr));gap:12px}
.card{background:var(--card);border:1px solid var(--border);border-radius:10px;padding:12px;margin-bottom:14px}
.card.fusion{border-color:#533b7a}
.card.alien{margin-bottom:0}
.head{display:flex;gap:12px;align-items:center}
.spr{width:56px;height:56px;object-fit:contain;background:#0b111d;border:1px solid #24344e;border-radius:8px;padding:4px;flex-shrink:0}
.title{font-size:15px;font-weight:700;color:#fff}
.badge{display:inline-block;padding:1px 7px;border-radius:999px;font-size:11px;font-weight:700;margin-right:4px;border:1px solid transparent}
.b-piercing{background:#18304d;color:#6ec3ff;border-color:#3a79b8}
.b-normal{background:#1a3629;color:#73f2a9;border-color:#37875d}
.b-laser{background:#3a1945;color:#f584ff;border-color:#9b45b8}
.b-time{background:#123747;color:#5ae8ff;border-color:#2e8ba8}
.b-shock{background:#0f2e48;color:#4af2ff;border-color:#29c6e8}
.b-support{background:#183b36;color:#64f7dd;border-color:#339988}
.act-box{margin-top:7px;padding:6px 10px;border-radius:7px;background:#102338;border:1px solid #3598d4;font-size:12px;color:#dff6ff}
.b-gold{background:#382b0c;color:var(--gold);border-color:#9e7821}
.b-purple{background:#2d1647;color:#d6a6ff;border-color:#7d47b8}
.b-red{background:#3d161f;color:#ff8a8a;border-color:#9e3847}
.stats{display:flex;flex-wrap:wrap;gap:10px;margin:7px 0;font-size:12px;color:#cfe3fa}
.role{color:var(--muted);font-size:12px;margin:2px 0 8px}
.paths{display:grid;grid-template-columns:repeat(3,1fr);gap:8px;margin-top:8px}
@media(max-width:980px){.paths{grid-template-columns:1fr}}
.path-box{background:#0e1523;border:1px solid #243552;border-radius:8px;padding:8px}
.path-hdr{font-size:11.5px;font-weight:700;text-transform:uppercase;margin-bottom:6px;letter-spacing:.4px}
.p-dmg{color:#ff9c6e}.p-spd{color:#ffe066}.p-rng{color:#6ee2ff}
.tier{display:flex;gap:7px;align-items:flex-start;padding:5px;border-radius:6px;margin-bottom:4px;background:#131c2d;border:1px solid #1f2e47}
.tier.t5{background:#241c09;border-color:#a88224}
.tier img{width:28px;height:28px;object-fit:contain;flex-shrink:0;margin-top:1px}
.t-name{font-weight:700;font-size:12px;color:#fff}
.t-cost{color:var(--gold);font-weight:700;margin-left:5px}
.t-desc{font-size:11.5px;color:#b8cde6}
.evos{display:grid;grid-template-columns:1fr 1fr;gap:8px;margin-top:8px}
@media(max-width:720px){.evos{grid-template-columns:1fr}}
.evo{border-radius:8px;padding:8px 10px;font-size:12px}
.evo.t4{background:#181633;border:1px solid #6d55b8}
.evo.t5{background:#2b1145;border:1px solid var(--cyan)}
.abilities{margin:6px 0 0;padding-left:16px;color:#d6e7fa;font-size:12px}
table{width:100%;border-collapse:collapse;background:var(--card);border-radius:8px;overflow:hidden;margin-bottom:14px}
th,td{border:1px solid var(--border);padding:7px 10px;text-align:center}
th{background:#19253a;color:var(--cyan)}
.hidden{display:none!important}
"""

def esc(v):
    return html.escape(str(v))

def dtype_badge(dt):
    cls = "b-" + str(dt).lower()
    return f'<span class="badge {cls}">{esc(dt)}</span>'

def describe_enemy_abilities(e):
    out = []
    ek = e.get("key", "")
    if e.get("is_cloaked"):
        out.append("Cloaked: Invisible to towers without Cloak detection (Laser/Slow/Railgun or Range Lv 2 / Relay).")
    if float(e.get("regen_pct_per_sec", 0)) > 0:
        out.append(f"Regeneration: Restores {float(e['regen_pct_per_sec'])*100:.1f}% max HP/sec continuously.")
    if float(e.get("shield_aura_radius", 0)) > 0:
        sr = int(round(float(e.get("shield_aura_reduction", 0.35)) * 100))
        out.append(f"Shield Aura: Projects a {int(e['shield_aura_radius'])}px energy dome cutting damage to nearby bugs by {sr}% (bypassed by Shield-Breaker).")
    if e.get("split_children"):
        ch = ", ".join(f"{v}x {k}" for k, v in e["split_children"].items()) if isinstance(e["split_children"], dict) else str(e["split_children"])
        out.append(f"Brood Split on Death: Releases {ch} when destroyed.")
    if e.get("spawns_time_echo"):
        out.append("Temporal Echo: Splits into a fast past-echo ghost copy on death.")
    if e.get("drop_pod_children"):
        dp = ", ".join(f"{v}x {k}" for k, v in e["drop_pod_children"].items()) if isinstance(e["drop_pod_children"], dict) else str(e["drop_pod_children"])
        out.append(f"Rolling Drop-Pods: Periodically deploys {dp} while marching down the track.")
    if ek == "stutter_hopper":
        out.append("Time-Skip Blink: Periodically blinks forward down the track (and occasionally flickers backward), dodging slow projectiles.")
    if float(e.get("rust_cloud_radius", 0)) > 0:
        dr = int(round(float(e.get("rust_cloud_dr", 0.30)) * 100))
        out.append(f"Rust Cloud on Death: Explodes in a {int(e['rust_cloud_radius'])}px cloud for {e.get('rust_cloud_duration', 5)}s granting nearby bugs {dr}% damage resistance.")
    if float(e.get("frost_range", 0)) > 0:
        out.append(f"Frost Pulse: Chills and pauses towers within {int(e['frost_range'])}px for {e.get('frost_duration', 2.0):.1f}s (cleared by Overclock).")
    if float(e.get("rewind_interval", 0)) > 0:
        rr = int(round(float(e.get("rewind_restore_ratio", 0.30)) * 100))
        out.append(f"Temporal Rewind Shell: Every {e['rewind_interval']:.0f}s rewinds backward and recovers {rr}% of lost HP.")
    if ek == "megala_moth":
        wdr = int(round(float(e.get("wing_dr_bonus_per_wing", 0.10)) * 100))
        wsp = int(round(float(e.get("wing_speed_bonus_per_wing", 0.15)) * 100))
        out.append(f"5 Hit-Zone Final Boss: Central Body (Strongest) + 2 Front Wings (First) + 2 Rear Wings (Last). Each intact wing grants +{wsp}% speed and +{wdr}% Body DR.")
    if ek == "megala_moth_wing":
        out.append("Detachable Boss Wing Hit-Zone: Popping wings strips Megala-Moth's speed boost and Body damage reduction.")
    if not out:
        out.append(f"{e.get('armour_label', 'Standard')} frontline pest (no active special ability).")
    return out

def render_tower(t):
    is_c = t["is_combo"]
    is_drone = bool(t.get("is_drone_bay", False))
    d_cnt = int(t.get("drone_count", 0))
    dps = t["damage"] * t["fire_rate"] * (max(1, d_cnt) if is_drone else 1)
    rec_html = ""
    if is_c and len(t["recipe"]) == 2:
        r0_lbl = "Drone Bay" if t["recipe"][0] == "annihilator" else t["recipe"][0].title()
        r1_lbl = "Drone Bay" if t["recipe"][1] == "annihilator" else t["recipe"][1].title()
        rec_html = f'<span class="badge b-purple">{esc(r0_lbl)} + {esc(r1_lbl)}</span>'
        cost_html = f'<span class="badge b-gold">Outright ${t["buy_cost"]} | Fuse +${t["merge_fee"]}</span>'
    else:
        cost_html = f'<span class="badge b-gold">Build ${t["buy_cost"]}</span>'
    drone_badge = f'<span class="badge b-time">{d_cnt}x Flying Drones</span>' if is_drone else ""
    if t["is_support_only"]:
        r0 = int(round((t["aura_rate"][0] if t["aura_rate"] else 0) * 100))
        r5 = int(round((t["aura_rate"][-1] if t["aura_rate"] else 0) * 100))
        d0 = int(round((t["aura_dmg"][0] if t["aura_dmg"] else 0) * 100))
        d5 = int(round((t["aura_dmg"][-1] if t["aura_dmg"] else 0) * 100))
        g0 = int(round((t["aura_range"][0] if t["aura_range"] else 0) * 100))
        g5 = int(round((t["aura_range"][-1] if t["aura_range"] else 0) * 100))
        stat_html = f"<span><b>Aura Radius:</b> {int(t['range'])}px</span><span><b>Rate Aura:</b> +{r0}% to +{r5}%</span><span><b>Dmg Aura:</b> +{d0}% to +{d5}%</span><span><b>Rng Aura:</b> +{g0}% to +{g5}%</span>"
    else:
        sp = f"<span><b>Splash:</b> {int(t['splash_radius'])}px</span>" if t["splash_radius"] > 0 else ""
        rng_txt = "Global (Map-Wide)" if float(t["range"]) >= 9000 else f"{int(t['range'])}px"
        d_note = f"<span><b>Wing:</b> {d_cnt} Drones (Circle/Fig-8/Line -> Lock Spot -> Pursuit)</span>" if is_drone else ""
        stat_html = f"<span><b>Dmg/Shot:</b> {t['damage']:.1f}</span><span><b>Fire Rate:</b> {t['fire_rate']:.2f}/s</span><span><b>Base DPS:</b> {dps:.1f}</span><span><b>Range:</b> {rng_txt}</span>{sp}{d_note}"
    paths_html = []
    for sk, pcls, plbl in [("damage", "p-dmg", "Path 1"), ("fire_rate", "p-spd", "Path 2"), ("range", "p-rng", "Path 3")]:
        tr = t["tracks"][sk]
        rows = []
        for u in tr["tiers"]:
            t5c = " t5" if u["tier"] == 5 else ""
            rows.append(
                f'<div class="tier{t5c}"><img src="{esc(u["icon"])}" alt="" />'
                f'<div><div class="t-name">T{u["tier"]}: {esc(u["name"])}<span class="t-cost">${u["cost"]}</span></div>'
                f'<div class="t-desc">{esc(u["desc"])}</div></div></div>'
            )
        paths_html.append(f'<div class="path-box"><div class="path-hdr {pcls}">{plbl}: {esc(tr["track_name"])}</div>{"".join(rows)}</div>')
    evo_html = ""
    if is_c and (t["t4"] or t["t5"]):
        t4 = t["t4"]
        t5 = t["t5"]
        b4 = f'<div class="evo t4"><b>Tier 4 Evo — {esc(t4.get("name",""))} (${t4.get("cost",0)}):</b> {esc(t4.get("desc",""))}</div>' if t4 else ""
        b5 = f'<div class="evo t5"><b>[APEX T5] {esc(t5.get("name",""))} (${t5.get("cost",0)}):</b> {esc(t5.get("desc",""))}</div>' if t5 else ""
        evo_html = f'<div class="evos">{b4}{b5}</div>'
    act = t.get("active_ability") or {}
    act_html = f'<div class="act-box"><b>ACTIVE ABILITY — {esc(act.get("name",""))} ({int(act.get("cooldown",30))}s CD):</b> {esc(act.get("desc",""))}</div>' if act else ""
    d_img_html = f'<img class="spr" src="{esc(t["drone_sprite"])}" alt="Flying Drone" title="Flying Drone" />' if t.get("drone_sprite") else ""
    kind = "fusion" if is_c else "base"
    search_blob = f"{t['key']} {t['name']} {t['damage_type']} {t['role']} {t['lore']} {act.get('name','')} {act.get('desc','')} " + " ".join(
        u["name"] + " " + u["desc"] for sk in ["damage", "fire_rate", "range"] for u in t["tracks"][sk]["tiers"]
    ) + f" {t['t4'].get('name','')} {t['t4'].get('desc','')} {t['t5'].get('name','')} {t['t5'].get('desc','')}"
    return (
        f'<div class="card {kind}" data-cat="{kind}" data-search="{esc(search_blob.lower())}">'
        f'<div class="head"><img class="spr" src="{esc(t["sprite"])}" alt="{esc(t["name"])}" />{d_img_html}'
        f'<div><div class="title">{esc(t["name"])} <small style="color:var(--muted)">({esc(t["key"])})</small></div>'
        f'<div style="margin-top:4px">{dtype_badge(t["damage_type"])}{cost_html}{rec_html}{drone_badge}</div>'
        f'<div class="role">{esc(t["role"])} {("— " + esc(t["lore"])) if t["lore"] else ""}</div></div></div>'
        f'<div class="stats">{stat_html}</div>{act_html}'
        f'<div class="paths">{"".join(paths_html)}</div>{evo_html}</div>'
    )

def render_alien(e):
    tags = "".join(f'<span class="badge b-purple">{esc(tg)}</span>' for tg in e.get("armour_tags", []))
    clk = '<span class="badge b-red">CLOAKED</span>' if e.get("is_cloaked") else ""
    rift = f'<span class="badge b-gold">Rift: {esc(e["rift_title"])}</span>' if e.get("rift_title") else ""
    ab_li = "".join(f"<li>{esc(a)}</li>" for a in describe_enemy_abilities(e))
    sblob = f"{e['key']} {e['name']} {e.get('armour_label','')} {e.get('desc','')} {e.get('rift_title','')} " + " ".join(describe_enemy_abilities(e))
    return (
        f'<div class="card alien" data-cat="alien" data-search="{esc(sblob.lower())}">'
        f'<div class="head"><img class="spr" src="{esc(e["sprite"])}" alt="{esc(e["name"])}" />'
        f'<div><div class="title">{esc(e["name"])} <small style="color:var(--muted)">(W{int(e.get("first_wave",1))}+)</small></div>'
        f'<div style="margin-top:4px">{tags}{clk}{rift}</div></div></div>'
        f'<div class="stats"><span><b>Base HP:</b> {int(e.get("base_hp",0)):,}</span>'
        f'<span><b>Speed:</b> {float(e.get("speed_mult",1.0)):.2f}x</span>'
        f'<span><b>Bounty:</b> b${int(e.get("bounty_b",0))}</span>'
        f'<span><b>Spawn:</b> s${int(e.get("spawn_cost_s",0))}</span>'
        f'<span><b>Leak:</b> -{int(e.get("leak_cost",1))}L</span></div>'
        f'<ul class="abilities">{ab_li}</ul></div>'
    )

def main():
    data = json.loads(SRC.read_text(encoding="utf-8"))
    bases = [t for t in data["towers"] if not t["is_combo"]]
    fusions = [t for t in data["towers"] if t["is_combo"]]
    enemies = sorted(data["enemies"], key=lambda x: (int(x.get("first_wave", 99)), float(x.get("base_hp", 0))))
    dm = data["damage_matrix"]
    dm_rows = ""
    for dt in ["Normal", "Piercing", "Laser", "Time", "Shock"]:
        cells = "".join(f"<td>{float(dm[dt][at]):.2f}x</td>" for at in ["Standard", "Armored", "Reflective", "Mutated"])
        dm_rows += f"<tr><th>{dt}</th>{cells}</tr>"
    ref_rows = "".join(
        f"<tr><td><b>T{k}: {esc(v['name'])}</b></td><td>${v['cost']}</td><td>${v['rate_per_sec']:.2f}/s</td><td>{int(round(v.get('clean_wave_bonus_pct',0)*100))}%</td><td>{int(round(v.get('bank_interest_pct',0)*100))}% (cap ${v.get('bank_interest_cap',0)})</td><td style='text-align:left'>{esc(v['desc'])}</td></tr>"
        for k, v in sorted(data["refinery_tech"].items(), key=lambda kv: int(kv[0]))
    )
    js = """
    const tabs=document.querySelectorAll('.tab[data-f]'),q=document.getElementById('q');
    let cur='all';
    function apply(){const s=(q.value||'').trim().toLowerCase();
      document.querySelectorAll('[data-cat]').forEach(el=>{
        const cat=el.getAttribute('data-cat');
        const okTab=(cur==='all')||(cur==='towers'&&(cat==='base'||cat==='fusion'))||(cur===cat);
        const okQ=!s||(el.getAttribute('data-search')||'').includes(s);
        el.classList.toggle('hidden',!(okTab&&okQ));
      });
      document.querySelectorAll('section[data-sec]').forEach(sec=>{
        const sc=sec.getAttribute('data-sec');
        sec.classList.toggle('hidden',cur!=='all'&&cur!==sc&&!(cur==='towers'&&(sc==='base'||sc==='fusion')));
      });
    }
    tabs.forEach(b=>b.onclick=()=>{tabs.forEach(x=>x.classList.remove('active'));b.classList.add('active');cur=b.dataset.f;apply();});
    q.oninput=apply;
    document.getElementById('togglePaths').onclick=()=>{document.querySelectorAll('.paths').forEach(p=>p.classList.toggle('hidden'));};
    """
    html_out = f"""<!DOCTYPE html><html lang="en"><head><meta charset="UTF-8" /><meta name="viewport" content="width=device-width,initial-scale=1" />
<title>Time Defense — Complete Tower, Upgrade &amp; Alien Spec Codex (BTD6 5-2-0)</title><style>{CSS}</style></head><body>
<header><div><h1>TIME DEFENSE — COMPLETE FIELD SPEC CODEX</h1><div class="sub">Rock 42 Automated Mining · 7 Base Towers · 28 Bespoke Fusions (525 Upgrades, 5-2-0 Crosspath) · 17 Aliens + Boss Hit-Zones</div></div>
<div class="controls">
<button class="tab active" data-f="all">All</button>
<button class="tab" data-f="base">Base (7)</button>
<button class="tab" data-f="fusion">Fusions (28)</button>
<button class="tab" data-f="alien">Aliens ({len(enemies)})</button>
<button class="tab" data-f="meta">Matrix &amp; Econ</button>
<button class="tab" id="togglePaths">Toggle 3x5 Trees</button>
<input class="search" id="q" placeholder="Search tower, upgrade, or alien..." />
</div></header><main>
<section data-sec="base"><h2>1. Base Towers (7 Building Blocks — 5-2-0 Crosspath)</h2>{"".join(render_tower(t) for t in bases)}</section>
<section data-sec="fusion"><h2>2. Combined Towers (All 28 Bespoke Fusion 3x5 Trees + T4 Evo + T5 Apex)</h2>{"".join(render_tower(t) for t in fusions)}</section>
<section data-sec="alien"><h2>3. Rock 42 Alien Bestiary (All Space Termites, Ants &amp; Megala-Moth Boss)</h2><div class="grid-aliens">{"".join(render_alien(e) for e in enemies)}</div></section>
<section data-sec="meta"><h2>4. 5x4 Damage Effectiveness Matrix &amp; Refinery Tech</h2>
<table><tr><th>Damage Type \\ Armor</th><th>Standard</th><th>Armored</th><th>Reflective</th><th>Mutated</th></tr>{dm_rows}</table>
<table><tr><th>Refinery Tech</th><th>Cost</th><th>Income/Ref</th><th>Clean Wave</th><th>Bank Interest</th><th>Effect</th></tr>{ref_rows}</table>
</section></main><script>{js}</script></body></html>"""
    OUT.write_text(html_out, encoding="utf-8")
    print(f"GENERATED_CODEX_OK bytes={len(html_out)} bases={len(bases)} fusions={len(fusions)} aliens={len(enemies)}")

if __name__ == "__main__":
    main()
