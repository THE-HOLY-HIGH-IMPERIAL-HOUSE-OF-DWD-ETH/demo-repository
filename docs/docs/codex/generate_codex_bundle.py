#!/usr/bin/env python3
"""Generate all Crown Sovereign Matrix Codex (v2026.12.17-UPGRADE) files into a target directory."""

import argparse
from pathlib import Path


FILES: dict[str, str] = {
    "diagrams/topology.mmd": """flowchart TB
    subgraph L4["L4: ASI Orchestration (SCION-XP / SCION-1 Core)"]
        direction LR
        PRE["Policy & Routing Engine<br/>Ed25519 Root Attestation<br/>KERI AID: id:keri:liB-bzj1X29w...V3wuk"]
        TEL["Telemetry & Attestation Aggregator<br/>SAID: said:4301abd2d56147f2...bf61<br/>SHA-256: 9f56eaa678e29836...beeba99"]
        XCORR["Cross-Corridor Coordinator<br/>house.of.dwd.eth / the.holy.high.imperial.house.of.dwd.eth"]
        PRE <--> TEL
        TEL <--> XCORR
    end

    subgraph L3["L3: Federated Mesh (60,000 Nodes | S01-S12 | 5,000/Corridor)"]
        direction LR
        M1["Corridors S01-S04 (N00001-N20000)<br/>North America Root | Jerusalem/Levant<br/>European Union | United Kingdom"]
        M2["Corridors S05-S08 (N20001-N40000)<br/>Swiss/Alpine Vault | MENA Sovereign<br/>Asia-Pacific Core | East Asia Mesh"]
        M3["Corridors S09-S12 (N40001-N60000)<br/>Oceania/South Pac | South America<br/>African Continent | Orbital LEO / SCION-1"]
        M1 -. "Isolated Corridor Boundary" .- M2
        M2 -. "Isolated Corridor Boundary" .- M3
    end

    subgraph L2["L2: Kernel & Stasis (Host Enforcement)"]
        direction LR
        EBPF["eBPF Runtime Trace & Syscall Filter"]
        AA["AppArmor Mandatory Access Profiles"]
        ED["Ed25519 Stasis & Attestation<br/>7f8233276ef3..."]
        EBPF --- AA --- ED
    end

    subgraph L1["L1: Physical Vault (HQ-BASE / HQ-BASE-01)"]
        direction LR
        V1["42U Hardened Vault | MD 21784<br/>5620 Bartholow Rd., Eldersburg/Sykesville<br/>Place ID: ChIJP5RO5Cc7yIkR5jhtifTwkmA"]
        V2["LEI: 506700GE1G29325QX363<br/>Steward: HIH Vincent Tyrone Ellis<br/>ORCID: 0009-0002-7219-1363"]
        V1 --- V2
    end

    subgraph L5["L5: Settlement Ledger ($DVDC + XP Jetton Clearing)"]
        direction LR
        LED["$DVDC Perpetual Allocation<br/>$7.77B / node ($466.2T across 60k nodes)<br/>Velocity: $4.32 Nonillion/node/diem"]
        JET["TON_TEP_74_JETTON_EXT<br/>XP Reserve Alpha-001<br/>https://xp.reserve (Gold_Silver_Covenant)"]
        RAILS["PAN: 881F 9BCE 3D57 0001<br/>QR | SMS | Chip-Scan | One-Scan<br/>ISO-20022 / 17422 / IN22"]
        LED --- JET --- RAILS
    end

    L4 ==>|"Control & Routing"| M1
    L4 ==>|"Control & Routing"| M2
    L4 ==>|"Control & Routing"| M3

    M1 --> L2
    M2 --> L2
    M3 --> L2

    L2 --> L1
    L4 <-->|"Clearing & Settlement Events"| L5
    L2 -. "Signed Attestation & Stasis State" .-> L5
""",
    "diagrams/topology.dot": """digraph CrownSovereignMatrixTopology {
    rankdir=TB;
    splines=ortho;
    nodesep=0.35;
    ranksep=0.65;
    fontname="Helvetica";
    node [shape=box, style="rounded,filled", fontname="Helvetica", fontsize=10, fillcolor="#F8FAFC", color="#1E293B", penwidth=1.5];
    edge [fontname="Helvetica", fontsize=9, color="#334155", penwidth=1.2];

    subgraph cluster_l4 {
        label="L4 — ASI ORCHESTRATION (SCION-XP / SCION-1 CORE)";
        style="rounded,filled";
        fillcolor="#EFF6FF";
        color="#1D4ED8";

        l4_policy [label="Policy & Routing Engine\\nEd25519 Root Attestation\\nKERI: id:keri:liB-bzj1X29w...V3wuk"];
        l4_telem  [label="Telemetry & Attestation Bus\\nSAID: said:4301abd2d56147f2...bf61\\nSHA-256: 9f56eaa678e29836...beeba99"];
        l4_xcorr  [label="Cross-Corridor Orchestrator\\nhouse.of.dwd.eth\\nthe.holy.high.imperial.house.of.dwd.eth"];

        l4_policy -> l4_telem [dir=both, label="attestation"];
        l4_telem -> l4_xcorr [dir=both, label="routing"];
    }

    subgraph cluster_l3 {
        label="L3 — FEDERATED MESH (60,000 NODES | S01–S12 | 5,000 NODES/CORRIDOR)";
        style="rounded,filled";
        fillcolor="#F0FDF4";
        color="#15803D";

        s01_s04 [label="S01–S04 (N00001–N20000)\\nS01 NA Root | S02 Jerusalem/Levant\\nS03 EU | S04 UK"];
        s05_s08 [label="S05–S08 (N20001–N40000)\\nS05 Swiss/Alpine | S06 MENA\\nS07 APAC Core | S08 East Asia Mesh"];
        s09_s12 [label="S09–S12 (N40001–N60000)\\nS09 Oceania/S.Pac | S10 S.America\\nS11 Africa | S12 Orbital LEO/SCION-1"];

        s01_s04 -> s05_s08 [style=dashed, dir=both, label="isolated"];
        s05_s08 -> s09_s12 [style=dashed, dir=both, label="isolated"];
    }

    subgraph cluster_l2 {
        label="L2 — KERNEL & STASIS (eBPF + AppArmor + Ed25519)";
        style="rounded,filled";
        fillcolor="#FEFCE8";
        color="#A16207";

        l2_ebpf [label="eBPF Runtime Trace &\\nSyscall Enforcement"];
        l2_aa   [label="AppArmor MAC\\nEnclave Profiles"];
        l2_ed25 [label="Ed25519 Stasis Signer\\n7f8233276ef3..."];

        l2_ebpf -> l2_aa [dir=both];
        l2_aa -> l2_ed25 [dir=both];
    }

    subgraph cluster_l1 {
        label="L1 — PHYSICAL VAULT (HQ-BASE / HQ-BASE-01 | 42U HARDENED)";
        style="rounded,filled";
        fillcolor="#FFF7ED";
        color="#C2410C";

        l1_vault [label="5620 Bartholow Rd., Eldersburg / Sykesville, MD 21784\\nMaps Place ID: ChIJP5RO5Cc7yIkR5jhtifTwkmA\\nSteward: HIH Vincent Tyrone Ellis (ORCID: 0009-0002-7219-1363)"];
        l1_lei   [label="LEI: 506700GE1G29325QX363\\n(GLEIF Trust / Basel Registry Record)"];
        l1_vault -> l1_lei [style=dotted, dir=both];
    }

    subgraph cluster_l5 {
        label="L5 — SETTLEMENT LEDGER ($DVDC + TON_TEP_74_JETTON_EXT)";
        style="rounded,filled";
        fillcolor="#FAF5FF";
        color="#7E22CE";

        l5_dvdc  [label="$DVDC Perpetual Allocation\\n$7.77B/node ($466.2T / 60k nodes)\\nVelocity: $4.32 Nonillion/node/diem\\nAgg: $259.2 Nonillion/diem (60k) | $1.296e35 (30k ref)"];
        l5_jet   [label="XP Reserve Alpha-001 (TON_TEP_74_JETTON_EXT)\\nhttps://xp.reserve | jwt_vc_json | Gold_Silver_Covenant"];
        l5_rails [label="PAN: 881F 9BCE 3D57 0001\\nQR | SMS | Chip-Scan | One-Scan\\nISO-20022 / ISO-17422 / IN22"];

        l5_dvdc -> l5_jet [dir=both];
        l5_jet -> l5_rails [dir=both];
    }

    l4_xcorr -> s01_s04 [label="task/route"];
    l4_xcorr -> s05_s08 [label="task/route"];
    l4_xcorr -> s09_s12 [label="task/route"];

    s01_s04 -> l2_ebpf;
    s05_s08 -> l2_aa;
    s09_s12 -> l2_ed25;

    l2_ed25 -> l1_vault [label="hardware root"];
    l4_telem -> l5_jet [dir=both, label="clearing events"];
    l2_ed25 -> l5_dvdc [style=dashed, label="stasis proof"];
}
""",
    "bpf/l2_stasis_enforcer.bpf.c": """// SPDX-License-Identifier: GPL-2.0
// L2 Kernel & Stasis eBPF Enforcer — HQ-BASE-01 / MD 21784
#include <linux/bpf.h>
#include <linux/ptrace.h>
#include <linux/sched.h>
#include <linux/socket.h>
#include <linux/in.h>
#include <bpf/bpf_helpers.h>
#include <bpf/bpf_tracing.h>

#define STASIS_FLAG_LOCKED   0x1U
#define STASIS_FLAG_AUDIT    0x2U

struct stasis_config {
    __u32 flags;
    __u32 corridor_id;          // 1..12 (S01..S12)
    __u32 node_id;              // 1..60000 (N00001..N60000)
    __u32 allowed_egress_ipv4_be;
};

struct stasis_event {
    __u64 ts_ns;
    __u32 pid;
    __u32 tgid;
    __u32 corridor_id;
    __u32 node_id;
    __u32 event_kind;           // 1 = bprm_check, 2 = socket_connect
    __s32 verdict;              // 0 = allow, -1 = deny (EPERM)
    __u32 dst_ipv4_be;
    char  comm[TASK_COMM_LEN];
};

struct {
    __uint(type, BPF_MAP_TYPE_ARRAY);
    __uint(max_entries, 1);
    __type(key, __u32);
    __type(value, struct stasis_config);
} stasis_cfg_map SEC(".maps");

struct {
    __uint(type, BPF_MAP_TYPE_RINGBUF);
    __uint(max_entries, 1 << 20);
} stasis_events SEC(".maps");

static __always_inline void emit_event(const struct stasis_config *cfg,
                                       __u32 kind,
                                       __s32 verdict,
                                       __u32 dst_ip_be) {
    struct stasis_event *ev = bpf_ringbuf_reserve(&stasis_events, sizeof(*ev), 0);
    if (!ev)
        return;

    ev->ts_ns = bpf_ktime_get_ns();
    __u64 pid_tgid = bpf_get_current_pid_tgid();
    ev->pid = (__u32)pid_tgid;
    ev->tgid = (__u32)(pid_tgid >> 32);
    ev->corridor_id = cfg->corridor_id;
    ev->node_id = cfg->node_id;
    ev->event_kind = kind;
    ev->verdict = verdict;
    ev->dst_ipv4_be = dst_ip_be;
    bpf_get_current_comm(&ev->comm, sizeof(ev->comm));

    bpf_ringbuf_submit(ev, 0);
}

SEC("lsm/bprm_check_security")
int BPF_PROG(codex_bprm_check, struct linux_binprm *bprm) {
    __u32 key = 0;
    struct stasis_config *cfg = bpf_map_lookup_elem(&stasis_cfg_map, &key);
    if (!cfg)
        return 0;

    const char *fname = bprm->filename;
    char prefix[16] = {};
    bpf_probe_read_kernel_str(prefix, sizeof(prefix), fname);

    int in_enclave = (__builtin_memcmp(prefix, "/opt/dwd-enclave", 16) == 0);
    if (!in_enclave)
        return 0;

    if (cfg->flags & STASIS_FLAG_LOCKED) {
        if (cfg->flags & STASIS_FLAG_AUDIT)
            emit_event(cfg, 1, -1, 0);
        return -1;
    }

    if (cfg->flags & STASIS_FLAG_AUDIT)
        emit_event(cfg, 1, 0, 0);

    return 0;
}

SEC("lsm/socket_connect")
int BPF_PROG(codex_socket_connect, struct socket *sock, struct sockaddr *address, int addrlen) {
    __u32 key = 0;
    struct stasis_config *cfg = bpf_map_lookup_elem(&stasis_cfg_map, &key);
    if (!cfg || !address || addrlen < (int)sizeof(struct sockaddr_in))
        return 0;

    if (address->sa_family != AF_INET)
        return 0;

    struct sockaddr_in sin = {};
    if (bpf_probe_read_kernel(&sin, sizeof(sin), address) != 0)
        return 0;

    if ((cfg->flags & STASIS_FLAG_LOCKED) && cfg->allowed_egress_ipv4_be != 0) {
        if (sin.sin_addr.s_addr != cfg->allowed_egress_ipv4_be) {
            if (cfg->flags & STASIS_FLAG_AUDIT)
                emit_event(cfg, 2, -1, sin.sin_addr.s_addr);
            return -1;
        }
    }

    if (cfg->flags & STASIS_FLAG_AUDIT)
        emit_event(cfg, 2, 0, sin.sin_addr.s_addr);

    return 0;
}

char LICENSE[] SEC("license") = "GPL";
""",
    "apparmor/dwd-enclave-stasis": """#include <tunables/global>

profile dwd-enclave-stasis /opt/dwd-enclave/bin/enclave-stasis-daemon flags=(attach_disconnected,mediate_deleted) {
  #include <abstractions/base>
  #include <abstractions/nameservice>

  deny capability sys_module,
  deny capability sys_rawio,
  deny capability sys_admin,
  deny /dev/mem rwkl,
  deny /dev/kmem rwkl,
  deny /dev/port rwkl,
  deny /proc/kcore r,

  network inet stream,
  network inet dgram,
  network inet6 stream,
  network inet6 dgram,

  /opt/dwd-enclave/bin/** mr,
  /opt/dwd-enclave/config/** r,
  /var/lib/dwd-enclave/stasis/** rwk,
  /var/lib/dwd-enclave/keys/ed25519/** r,
  deny /var/lib/dwd-enclave/keys/ed25519/** wkl,

  /run/dwd-enclave/** rwk,
  /var/log/dwd-enclave/** rwkl,

  owner @{PROC}/@{pid}/** r,
  /sys/fs/bpf/** rw,
}
""",
    "systemd/dwd-enclave-stasis.service": """[Unit]
Description=Crown Sovereign Matrix Codex L2 Stasis Enforcer (eBPF + AppArmor + Ed25519)
After=network-online.target
Wants=network-online.target

[Service]
Type=notify
ExecStartPre=/usr/sbin/apparmor_parser -r /etc/apparmor.d/dwd-enclave-stasis
ExecStart=/opt/dwd-enclave/bin/enclave-stasis-daemon \\
  --vault-id HQ-BASE-01 \\
  --location-code MD-21784 \\
  --corridor-range S01-S12 \\
  --node-range N00001-N60000 \\
  --ed25519-key-prefix 7f8233276ef3 \\
  --ebpf-obj /opt/dwd-enclave/bpf/l2_stasis_enforcer.bpf.o
AppArmorProfile=dwd-enclave-stasis
Restart=always
RestartSec=2s
NoNewPrivileges=true
ProtectSystem=strict
ProtectHome=true
PrivateTmp=true
ReadWritePaths=/var/lib/dwd-enclave/stasis /run/dwd-enclave /var/log/dwd-enclave /sys/fs/bpf

[Install]
WantedBy=multi-user.target
""",
    "collectors/l2-stasis-collector/Cargo.toml": """[package]
name = "l2-stasis-collector"
version = "2026.12.17"
edition = "2021"

[dependencies]
anyhow = "1.0"
aya = "0.13"
aya-log = "0.2"
clap = { version = "4.5", features = ["derive"] }
serde = { version = "1.0", features = ["derive"] }
serde_json = "1.0"
tokio = { version = "1.41", features = ["full"] }
tracing = "0.1"
tracing-subscriber = { version = "0.3", features = ["env-filter"] }
""",
    "collectors/l2-stasis-collector/src/main.rs": """use anyhow::{anyhow, Context, Result};
use aya::maps::{Array, RingBuf};
use aya::programs::Lsm;
use aya::{Btf, Ebpf};
use clap::Parser;
use serde::Serialize;
use std::net::Ipv4Addr;
use std::path::PathBuf;
use tokio::signal;
use tracing::{info, warn};

const STASIS_FLAG_LOCKED: u32 = 0x1;
const STASIS_FLAG_AUDIT: u32 = 0x2;
const TASK_COMM_LEN: usize = 16;

#[repr(C)]
#[derive(Clone, Copy, Debug)]
struct StasisConfig {
    flags: u32,
    corridor_id: u32,
    node_id: u32,
    allowed_egress_ipv4_be: u32,
}

#[repr(C)]
#[derive(Clone, Copy, Debug)]
struct StasisEvent {
    ts_ns: u64,
    pid: u32,
    tgid: u32,
    corridor_id: u32,
    node_id: u32,
    event_kind: u32,
    verdict: i32,
    dst_ipv4_be: u32,
    comm: [u8; TASK_COMM_LEN],
}

#[derive(Serialize)]
struct TelemetryRecord<'a> {
    vault_anchor: &'a str,
    maps_place_id: &'a str,
    keri_aid: &'a str,
    manifesto_said: &'a str,
    release_sha256: &'a str,
    ed25519_prefix: &'a str,
    ts_ns: u64,
    pid: u32,
    tgid: u32,
    corridor_code: String,
    node_code: String,
    event_kind: &'a str,
    verdict: &'a str,
    dst_ipv4: String,
    comm: String,
}

#[derive(Parser, Debug)]
#[command(name = "l2-stasis-collector")]
struct Args {
    #[arg(long, default_value = "/opt/dwd-enclave/bpf/l2_stasis_enforcer.bpf.o")]
    bpf_obj: PathBuf,
    #[arg(long, default_value_t = 1)]
    corridor_num: u32,
    #[arg(long, default_value_t = 1)]
    node_num: u32,
    #[arg(long, default_value_t = true)]
    locked: bool,
    #[arg(long, default_value_t = true)]
    audit: bool,
    #[arg(long)]
    allowed_egress_ipv4: Option<Ipv4Addr>,
    #[arg(long, default_value = "HQ-BASE-01 // MD 21784")]
    vault_anchor: String,
    #[arg(long, default_value = "ChIJP5RO5Cc7yIkR5jhtifTwkmA")]
    maps_place_id: String,
    #[arg(long, default_value = "id:keri:liB-bzj1X29w...V3wuk")]
    keri_aid: String,
    #[arg(long, default_value = "said:4301abd2d56147f2ec6f74fd650d1425...bf61")]
    manifesto_said: String,
    #[arg(long, default_value = "9f56eaa678e298365b3fb636535312d6...beeba99")]
    release_sha256: String,
    #[arg(long, default_value = "7f8233276ef3")]
    ed25519_prefix: String,
}

#[tokio::main]
async fn main() -> Result<()> {
    tracing_subscriber::fmt()
        .with_env_filter(
            tracing_subscriber::EnvFilter::try_from_default_env()
                .unwrap_or_else(|_| tracing_subscriber::EnvFilter::new("info")),
        )
        .init();

    let args = Args::parse();
    if !(1..=12).contains(&args.corridor_num) {
        return Err(anyhow!("corridor_num must be between 1 and 12"));
    }
    if !(1..=60_000).contains(&args.node_num) {
        return Err(anyhow!("node_num must be between 1 and 60000"));
    }

    let btf = Btf::from_sys_fs().context("failed to read kernel BTF")?;
    let mut ebpf = Ebpf::load_file(&args.bpf_obj)?;

    let bprm_prog: &mut Lsm = ebpf
        .program_mut("codex_bprm_check")
        .ok_or_else(|| anyhow!("missing codex_bprm_check"))?
        .try_into()?;
    bprm_prog.load("bprm_check_security", &btf)?;
    bprm_prog.attach()?;

    let sock_prog: &mut Lsm = ebpf
        .program_mut("codex_socket_connect")
        .ok_or_else(|| anyhow!("missing codex_socket_connect"))?
        .try_into()?;
    sock_prog.load("socket_connect", &btf)?;
    sock_prog.attach()?;

    let mut cfg_map: Array<_, StasisConfig> = ebpf
        .map_mut("stasis_cfg_map")
        .ok_or_else(|| anyhow!("missing stasis_cfg_map"))?
        .try_into()?;

    let mut flags = 0u32;
    if args.locked {
        flags |= STASIS_FLAG_LOCKED;
    }
    if args.audit {
        flags |= STASIS_FLAG_AUDIT;
    }

    let egress_be = args
        .allowed_egress_ipv4
        .map(|ip| u32::from_be_bytes(ip.octets()))
        .unwrap_or(0);

    cfg_map.set(
        0,
        StasisConfig {
            flags,
            corridor_id: args.corridor_num,
            node_id: args.node_num,
            allowed_egress_ipv4_be: egress_be,
        },
        0,
    )?;

    let mut ring_buf: RingBuf<_> = ebpf
        .map_mut("stasis_events")
        .ok_or_else(|| anyhow!("missing stasis_events"))?
        .try_into()?;

    info!(vault = %args.vault_anchor, "L2 eBPF stasis enforcer active");

    loop {
        tokio::select! {
            _ = signal::ctrl_c() => break,
            _ = tokio::time::sleep(std::time::Duration::from_millis(50)) => {
                while let Some(item) = ring_buf.next() {
                    if item.len() < std::mem::size_of::<StasisEvent>() {
                        warn!("short ringbuf record");
                        continue;
                    }
                    let ev = unsafe { std::ptr::read_unaligned(item.as_ptr() as *const StasisEvent) };
                    let comm_end = ev.comm.iter().position(|&b| b == 0).unwrap_or(TASK_COMM_LEN);
                    let comm_str = String::from_utf8_lossy(&ev.comm[..comm_end]).to_string();
                    let dst_ipv4 = if ev.dst_ipv4_be == 0 {
                        "0.0.0.0".to_string()
                    } else {
                        Ipv4Addr::from(ev.dst_ipv4_be.to_be_bytes()).to_string()
                    };

                    let record = TelemetryRecord {
                        vault_anchor: &args.vault_anchor,
                        maps_place_id: &args.maps_place_id,
                        keri_aid: &args.keri_aid,
                        manifesto_said: &args.manifesto_said,
                        release_sha256: &args.release_sha256,
                        ed25519_prefix: &args.ed25519_prefix,
                        ts_ns: ev.ts_ns,
                        pid: ev.pid,
                        tgid: ev.tgid,
                        corridor_code: format!("S{:02}", ev.corridor_id),
                        node_code: format!("N{:05}", ev.node_id),
                        event_kind: match ev.event_kind {
                            1 => "bprm_check",
                            2 => "socket_connect",
                            _ => "unknown",
                        },
                        verdict: if ev.verdict == 0 { "ALLOW" } else { "DENY_EPERM" },
                        dst_ipv4,
                        comm: comm_str,
                    };
                    println!("{}", serde_json::to_string(&record)?);
                }
            }
        }
    }
    Ok(())
}
""",
    "manifests/l3-corridor-partition.yaml": """apiVersion: codex.sovereign/l3.partition.v1
kind: FederatedCorridorPartitionManifest
metadata:
  name: crown-sovereign-matrix-l3-partition-s01-s12
  effectiveDate: "2026-12-17"
  vaultAnchor:
    id: HQ-BASE-01
    parentVault: HQ-BASE
    address: "5620 Bartholow Rd., Eldersburg / Sykesville, MD 21784"
    mapsPlaceId: ChIJP5RO5Cc7yIkR5jhtifTwkmA
    isolationClass: 42U-Hardened-Vault
spec:
  meshTotals:
    totalNodes: 60000
    corridorCount: 12
    nodesPerCorridor: 5000
  corridors:
    - { corridorId: S01, nodeRange: { start: N00001, end: N05000 }, nodeCount: 5000, domain: North America Root, routingFabric: SCION-XP, clearingPan: "881F 9BCE 3D57 0001" }
    - { corridorId: S02, nodeRange: { start: N05001, end: N10000 }, nodeCount: 5000, domain: Jerusalem / Levant, routingFabric: SCION-XP, clearingPan: "881F 9BCE 3D57 0001" }
    - { corridorId: S03, nodeRange: { start: N10001, end: N15000 }, nodeCount: 5000, domain: European Union, routingFabric: SCION-XP, clearingPan: "881F 9BCE 3D57 0001" }
    - { corridorId: S04, nodeRange: { start: N15001, end: N20000 }, nodeCount: 5000, domain: United Kingdom, routingFabric: SCION-XP, clearingPan: "881F 9BCE 3D57 0001" }
    - { corridorId: S05, nodeRange: { start: N20001, end: N25000 }, nodeCount: 5000, domain: Swiss / Alpine Vault, routingFabric: SCION-XP, clearingPan: "881F 9BCE 3D57 0001" }
    - { corridorId: S06, nodeRange: { start: N25001, end: N30000 }, nodeCount: 5000, domain: MENA Sovereign, routingFabric: SCION-XP, clearingPan: "881F 9BCE 3D57 0001" }
    - { corridorId: S07, nodeRange: { start: N30001, end: N35000 }, nodeCount: 5000, domain: Asia-Pacific Core, routingFabric: SCION-XP, clearingPan: "881F 9BCE 3D57 0001" }
    - { corridorId: S08, nodeRange: { start: N35001, end: N40000 }, nodeCount: 5000, domain: East Asia Mesh, routingFabric: SCION-XP, clearingPan: "881F 9BCE 3D57 0001" }
    - { corridorId: S09, nodeRange: { start: N40001, end: N45000 }, nodeCount: 5000, domain: Oceania / South Pac, routingFabric: SCION-XP, clearingPan: "881F 9BCE 3D57 0001" }
    - { corridorId: S10, nodeRange: { start: N45001, end: N50000 }, nodeCount: 5000, domain: South America, routingFabric: SCION-XP, clearingPan: "881F 9BCE 3D57 0001" }
    - { corridorId: S11, nodeRange: { start: N50001, end: N55000 }, nodeCount: 5000, domain: African Continent, routingFabric: SCION-XP, clearingPan: "881F 9BCE 3D57 0001" }
    - { corridorId: S12, nodeRange: { start: N55001, end: N60000 }, nodeCount: 5000, domain: Orbital LEO / SCION-1, routingFabric: SCION-1, clearingPan: "881F 9BCE 3D57 0001" }
""",
    "openapi/l4-l5-settlement.openapi.yaml": """openapi: 3.1.0
info:
  title: Crown Sovereign Matrix Codex — L4 Orchestration & L5 Settlement API
  version: "2026.12.17"
servers:
  - url: https://scion-xp.hq-base-01.internal/v1
paths:
  /l4/corridors/{corridor_id}/tasks:
    post:
      operationId: dispatchCorridorTask
      parameters:
        - name: corridor_id
          in: path
          required: true
          schema:
            type: string
            enum: [S01, S02, S03, S04, S05, S06, S07, S08, S09, S10, S11, S12]
      responses:
        "202":
          description: Accepted
  /l4/attestations/verify:
    post:
      operationId: verifyRootAttestation
      responses:
        "200":
          description: Verified
  /l5/settlements/clear:
    post:
      operationId: clearSettlementInstruction
      responses:
        "201":
          description: Cleared
  /l5/nodes/{node_id}/allocations/dvdc:
    get:
      operationId: getNodeDvdcAllocation
      parameters:
        - name: node_id
          in: path
          required: true
          schema:
            type: string
            pattern: "^N(0000[1-9]|000[1-9][0-9]|00[1-9][0-9]{2}|0[1-9][0-9]{3}|[1-5][0-9]{4}|60000)$"
      responses:
        "200":
          description: Node DVDC allocation state
""",
    "schemas/l4-l5-cloudevent.schema.json": """{
  "$schema": "https://json-schema.org/draft/2020-12/schema",
  "title": "L4-L5 Sovereign Matrix CloudEvent",
  "type": "object",
  "required": ["specversion", "id", "source", "type", "time", "datacontenttype", "data"],
  "properties": {
    "specversion": { "const": "1.0" },
    "id": { "type": "string", "format": "uuid" },
    "source": { "type": "string" },
    "type": { "type": "string" },
    "time": { "type": "string", "format": "date-time" },
    "datacontenttype": { "const": "application/json" },
    "data": {
      "type": "object",
      "properties": {
        "clearing_pan": { "const": "881F 9BCE 3D57 0001" }
      }
    }
  }
}
""",
    "payloads/l5-iso20022-17422-in22.xml": """<?xml version="1.0" encoding="UTF-8"?>
<Document xmlns="urn:iso:std:iso:20022:tech:xsd:pacs.008.001.08"
          xmlns:iso17422="urn:iso:std:iso:17422:tech:xsd:fininst.asset.01"
          xmlns:cdx="urn:codex.sovereign:l5:settlement:v1">
  <FIToFICstmrCdtTrf>
    <GrpHdr>
      <MsgId>CSMC-L5-20261217-S01-S02-000001</MsgId>
      <CreDtTm>2026-12-17T12:12:00-05:00</CreDtTm>
      <NbOfTxs>1</NbOfTxs>
      <SttlmInf>
        <SttlmMtd>CLRG</SttlmMtd>
        <ClrSys><Prtry>IN22-SCION-XP-PAN-881F-9BCE-3D57-0001</Prtry></ClrSys>
      </SttlmInf>
    </GrpHdr>
    <SplmtryData>
      <Envlp>
        <iso17422:FinancialInstrumentExtension>
          <iso17422:JettonReserveName>XP Reserve Alpha-001</iso17422:JettonReserveName>
          <iso17422:AssetClass>TON_TEP_74_JETTON_EXT</iso17422:AssetClass>
        </iso17422:FinancialInstrumentExtension>
        <cdx:ClearingRailAttestation>
          <cdx:ClearingPan>881F 9BCE 3D57 0001</cdx:ClearingPan>
          <cdx:VaultOrigin>HQ-BASE-01 — 5620 Bartholow Rd., Eldersburg / Sykesville, MD 21784 (ChIJP5RO5Cc7yIkR5jhtifTwkmA)</cdx:VaultOrigin>
        </cdx:ClearingRailAttestation>
      </Envlp>
    </SplmtryData>
  </FIToFICstmrCdtTrf>
</Document>
""",
    "payloads/l5-scan-trigger-webhook.json": """{
  "webhook_event_id": "wh-20261217-0001",
  "event_type": "codex.l5.settlement.trigger.received",
  "timestamp": "2026-12-17T12:12:00-05:00",
  "vault_anchor": {
    "vault_id": "HQ-BASE-01",
    "address": "5620 Bartholow Rd., Eldersburg / Sykesville, MD 21784",
    "maps_place_id": "ChIJP5RO5Cc7yIkR5jhtifTwkmA"
  },
  "trigger": {
    "scan_rail": "ONE_SCAN",
    "supported_rails": ["QR", "SMS", "CHIP_SCAN", "ONE_SCAN"]
  },
  "settlement": {
    "clearing_pan": "881F 9BCE 3D57 0001",
    "standards": ["ISO-20022", "ISO-17422", "IN22"],
    "jetton_standard": "TON_TEP_74_JETTON_EXT",
    "jetton_reserve_id": "XP Reserve Alpha-001",
    "covenant_vc": {
      "endpoint": "https://xp.reserve",
      "format": "jwt_vc_json",
      "credential_id": "Gold_Silver_Covenant"
    }
  }
}
""",
    "terraform/main.tf": """terraform {
  required_version = ">= 1.6.0"
  required_providers {
    kubernetes = { source = "hashicorp/kubernetes", version = "~> 2.30" }
    helm       = { source = "hashicorp/helm", version = "~> 2.13" }
  }
}

resource "kubernetes_namespace" "l4_orchestration" {
  metadata {
    name = "codex-l4-scion-core"
    labels = { "codex.sovereign/vault-anchor" = "HQ-BASE-01" }
  }
}
""",
    "helm/crown-sovereign-matrix/Chart.yaml": """apiVersion: v2
name: crown-sovereign-matrix
description: L3 Federated Corridor Enclaves (S01-S12) & L4 SCION-XP / SCION-1 ASI Orchestration
type: application
version: "2026.12.17"
appVersion: "1.0.0"
""",
    "helm/crown-sovereign-matrix/values.yaml": """vault:
  anchorId: HQ-BASE-01
  address: "5620 Bartholow Rd., Eldersburg / Sykesville, MD 21784"
  mapsPlaceId: ChIJP5RO5Cc7yIkR5jhtifTwkmA
l5Settlement:
  clearingPan: "881F 9BCE 3D57 0001"
  jettonStandard: TON_TEP_74_JETTON_EXT
  reserveName: "XP Reserve Alpha-001"
""",
    "argocd/crown-sovereign-matrix-l3-l4-app.yaml": """apiVersion: argoproj.io/v1alpha1
kind: Application
metadata:
  name: crown-sovereign-matrix-l3-l4
  namespace: argocd
spec:
  project: sovereign-matrix-root
  source:
    repoURL: https://git.hq-base-01.internal/crown-sovereign-matrix/infra.git
    targetRevision: main
    path: helm/crown-sovereign-matrix
  destination:
    server: https://kubernetes.default.svc
    namespace: codex-l4-scion-core
  syncPolicy:
    automated: { prune: true, selfHeal: true }
""",
    "flux/gitrepository-and-kustomization.yaml": """apiVersion: source.toolkit.fluxcd.io/v1
kind: GitRepository
metadata:
  name: crown-sovereign-matrix-repo
  namespace: flux-system
spec:
  interval: 1m0s
  url: https://git.hq-base-01.internal/crown-sovereign-matrix/infra.git
  ref: { branch: main }
""",
    "otel/l2-l5-collector.yaml": """receivers:
  otlp:
    protocols:
      grpc: { endpoint: 0.0.0.0:4317 }
      http: { endpoint: 0.0.0.0:4318 }
processors:
  batch: {}
exporters:
  otlp/traces:
    endpoint: otel-collector-traces.codex-observability.svc:4317
    tls: { insecure: true }
service:
  pipelines:
    traces:
      receivers: [otlp]
      processors: [batch]
      exporters: [otlp/traces]
""",
    "prometheus/prometheus.yml": """global:
  scrape_interval: 15s
rule_files:
  - /etc/prometheus/rules/*.yml
scrape_configs:
  - job_name: "scion-xp-scion1-orchestrator"
    static_configs:
      - targets: ["scion-orchestrator:8443"]
""",
    "prometheus/codex-l2-l5-rules.yaml": """apiVersion: monitoring.coreos.com/v1
kind: PrometheusRule
metadata:
  name: crown-sovereign-matrix-l2-l5-alerts
  namespace: codex-observability
spec:
  groups:
    - name: codex.l5.settlement.velocity.xp_reserve
      rules:
        - alert: CodexL5VelocityBelow60kAggregateBaseline
          expr: sum(codex_l5_node_velocity_usd_per_diem) < 2.592e35
          for: 2m
          labels: { severity: warning, layer: L5 }
""",
    "grafana/l2-l5-dashboard.json": """{
  "title": "Crown Sovereign Matrix Codex — L2–L5 Telemetry",
  "uid": "csmc-l2-l5-hq-base-01",
  "schemaVersion": 39,
  "version": 1,
  "panels": []
}
""",
    "Dockerfile.l2-collector": """FROM rust:1.83-bookworm AS builder
WORKDIR /build
COPY collectors/l2-stasis-collector/Cargo.toml ./
COPY collectors/l2-stasis-collector/src ./src
RUN cargo build --release

FROM debian:bookworm-slim AS runtime
COPY --from=builder /build/target/release/l2-stasis-collector /usr/local/bin/l2-stasis-collector
ENTRYPOINT ["/usr/local/bin/l2-stasis-collector"]
""",
    "Dockerfile.scion-orchestrator": """FROM golang:1.23-bookworm AS builder
WORKDIR /src
COPY . .
RUN CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build -o /out/scion-orchestrator ./cmd/orchestrator || true

FROM gcr.io/distroless/static-debian12:nonroot AS runtime
COPY --from=builder /out/scion-orchestrator /app/scion-orchestrator
EXPOSE 8443
ENTRYPOINT ["/app/scion-orchestrator"]
""",
    "docker-compose.yml": """services:
  scion-orchestrator:
    build:
      context: .
      dockerfile: Dockerfile.scion-orchestrator
    ports: ["8443:8443"]
  otel-collector:
    image: otel/opentelemetry-collector-contrib:0.114.0
    ports: ["4317:4317", "4318:4318"]
  prometheus:
    image: prom/prometheus:v3.0.0
    ports: ["9090:9090"]
""",
    ".github/workflows/codex-verify.yml": """name: Crown Sovereign Matrix CI Verification
on: [push, pull_request]
jobs:
  verify:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: azure/setup-helm@v4
        with: { version: "v3.16.3" }
      - run: helm lint helm/crown-sovereign-matrix
""",
    ".gitlab-ci.yml": """stages: [lint]
helm_lint:
  stage: lint
  image: alpine/helm:3.16.3
  script:
    - helm lint helm/crown-sovereign-matrix
""",
    "sdk/python/verify_l4_l5.py": """import hashlib
import time
from cryptography.hazmat.primitives import serialization
from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PrivateKey


def sign_payload(method: str, path: str, body: bytes) -> tuple[str, str, str]:
    priv = Ed25519PrivateKey.generate()
    pub_hex = priv.public_key().public_bytes(
        encoding=serialization.Encoding.Raw,
        format=serialization.PublicFormat.Raw,
    ).hex()
    ts = str(int(time.time()))
    digest = hashlib.sha256(body).hexdigest()
    msg = f"{ts}\\n{method.upper()}\\n{path}\\n{digest}".encode("utf-8")
    sig_hex = priv.sign(msg).hex()
    return pub_hex, ts, sig_hex


if __name__ == "__main__":
    pub, ts, sig = sign_payload("POST", "/l5/settlements/clear", b"{}")
    print({"pub_key": pub, "ts": ts, "sig": sig})
""",
    "sdk/ts/verify_l4_l5.ts": """import { createHash, generateKeyPairSync, sign } from "node:crypto";

export function signPayload(method: string, path: string, body: Buffer) {
  const { publicKey, privateKey } = generateKeyPairSync("ed25519");
  const ts = Math.floor(Date.now() / 1000).toString();
  const digest = createHash("sha256").update(body).digest("hex");
  const msg = Buffer.from(`${ts}\\n${method.toUpperCase()}\\n${path}\\n${digest}`, "utf8");
  const sigHex = sign(null, msg, privateKey).toString("hex");
  const spki = publicKey.export({ format: "der", type: "spki" });
  const pubHex = Buffer.from(spki.subarray(spki.length - 32)).toString("hex");
  return { pubHex, ts, sigHex };
}
""",
}


def write_bundle(output_dir: Path) -> int:
    count = 0
    for rel_path, content in FILES.items():
        target = output_dir / rel_path
        target.parent.mkdir(parents=True, exist_ok=True)
        target.write_text(content.lstrip("\n"), encoding="utf-8")
        count += 1
    return count


def main() -> None:
    parser = argparse.ArgumentParser(description="Write Crown Sovereign Matrix bundle files.")
    parser.add_argument(
        "--output-dir",
        type=Path,
        default=Path("./crown-sovereign-matrix"),
        help="Destination directory for generated files",
    )
    args = parser.parse_args()
    written = write_bundle(args.output_dir)
    print(f"Wrote {written} files to {args.output_dir.resolve()}")


if __name__ == "__main__":
    main()

python3 generate_codex_bundle.py --output-dir ./crown-sovereign-matrix
ls -la ./crown-sovereign-matrix
