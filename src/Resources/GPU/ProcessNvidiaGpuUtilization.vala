/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 * SPDX-FileCopyrightText: 2026 elementary, Inc. (https://elementary.io)
 */

/// Contains data about processes utilization of a given NVIDIA GPU
public class Monitor.ProcessNvidiaGpuUtilization : GLib.Object {
    private Nvml.ProcessUtilizationInfo* processes_utilization;
    private uint process_count = 0;

    public int64 last_update_timestamp { get; private set; }
    public double gpu_percentage { get; private set; }


    public ProcessNvidiaGpuUtilization (Pci.Dev pci_device) {
        this.last_update_timestamp = 0;
    }

    /// Update of the utilization values is needed if the time interval has ellapsed
    public bool needs_update (int update_interval) {
        return GLib.get_real_time () - last_update_timestamp > update_interval * 1e6;
    }

    /// Retrieve and store GPU utilization for every pids
    public void update_processes_info (Nvml.ProcessesUtilizationInfo processes_info) {
        debug ("updating processes NVIDIA GPU utilization");
        last_update_timestamp = GLib.get_real_time ();

        process_count = processes_info.processSamplesCount;
        processes_utilization = processes_info.procUtilArray;
    }

    /// Get the GPU utilization of a given PID. 
    public uint read (int pid) {
        for (int process_idx = 0; process_idx < process_count; ++process_idx) {
            var process_info = processes_utilization[process_idx];
            if (process_info.pid == pid) {
                // Bump 0 to 1, to make < 1% GPU usages visible
                return process_info.smUtil == 0 ? 1 : process_info.smUtil;
            }
        }

        return 0;
    }
}
