# Keep the services of this host in memory when the GitLab Runner jobs fill theirs.
#
# MemoryMin covers each unit's measured working set (anon + shmem + mapped code + swap,
# 2026-12-22, rounded up to 64 MiB); MemoryLow protects cold pages as best effort.
# The values are provisional: measure them again after the restart settles.
# OOMScoreAdjust makes the kernel pick a Runner process before these units: the Runner
# manager containers run at +200 (job containers are not measured yet).
# sshd protects its listener itself (-1000) and hands its start value to each login
# session, so it gets no OOMScoreAdjust.
{ lib, ... }:
let
  protect =
    {
      min,
      low ? null,
      oomScore ? -500,
    }:
    {
      MemoryMin = min;
    }
    // lib.optionalAttrs (low != null) { MemoryLow = low; }
    // lib.optionalAttrs (oomScore != null) { OOMScoreAdjust = oomScore; };
in
{
  systemd.services = {
    keycloak.serviceConfig =
      protect {
        min = "256M";
        low = "768M";
      }
      // {
        # A single OOM kill must not stop the unit for good; wait between tries, as the
        # other services of this host do, so a crash loop does not add to memory pressure.
        Restart = "on-failure";
        RestartSec = "5s";
      };
    nuget-server.serviceConfig = protect {
      min = "192M";
      low = "320M";
    };
    minio.serviceConfig = protect { min = "128M"; } // {
      Restart = "on-failure";
      RestartSec = "5s";
    };
    postgresql.serviceConfig = protect {
      min = "64M";
      low = "192M";
    };
    headscale.serviceConfig = protect { min = "64M"; };
    caddy.serviceConfig = protect { min = "64M"; };
    tailscaled.serviceConfig = protect { min = "64M"; };
    sshd.serviceConfig = protect {
      min = "64M";
      oomScore = null;
    };
  };

  # A unit's protection is bounded by its parent's (memory_recursiveprot):
  # the sums of the unit values plus 128 MiB each. memory.min and memory.low count apart.
  systemd.slices.system.sliceConfig = {
    MemoryMin = "1024M";
    MemoryLow = "1408M";
  };
}
