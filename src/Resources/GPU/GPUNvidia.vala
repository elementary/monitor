/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 * SPDX-FileCopyrightText: 2025-2026 elementary, Inc. (https://elementary.io)
 */

#if NVIDIA_SUPPORT
public class Monitor.GPUNvidia : IGPU, Object {

    public Gee.HashMap<string, HwmonTemperature> hwmon_temperatures { get; set; }

    public string hwmon_module_name { get; set; }

    public string driver_name { get; set; }

    public string name { get; set; }

    public int percentage { get; protected set; }

    public int memory_percentage { get; protected set; }

    public int fb_percentage { get; protected set; }

    public double memory_vram_used { get; protected set; }

    public double memory_vram_total { get; set; }

    public double temperature { get; protected set; }

    protected string sysfs_path { get; set; }

    private uint64 nvidia_memory_vram_total = 0;
    public int nvidia_fb_percentage = 0;
    private string bus_id;
    private bool initialized = false;
    private uint max_sample_size = 0;
    private ProcessNvidiaGpuUtilization nvidia_gpu_utilization;

    private Nvml.Device *device = null;
    private Nvml.ProcessesUtilizationInfo processes_utilization_info;

    public GPUNvidia (Pci.Access pci_access, Pci.Dev pci_device) {
        bus_id = "%08x:%02x:%02x.%x".printf (
            pci_device.domain, pci_device.bus, pci_device.dev, pci_device.func);

        name = pci_parse_name (pci_access, pci_device);
        name = "NVIDIA® " + name;

        sysfs_path = pci_parse_sysfs_path (pci_device);
        driver_name = pci_device.get_string_property (Pci.FILL_DRIVER);

#if NVIDIA_SUPPORT
        // Initialize NVIDIA Management Library
        initialized = check_nvml_success (Nvml.init (), "Failed to initialize NVIDIA GPU management");
        if (initialized) {
            info ("NVIDIA Management Library initialized");
            init_nv_device ();


            processes_utilization_info = Nvml.ProcessesUtilizationInfo () {
                version = Nvml.PROCESS_UTILISATION_UTILIZATION_V1,
                processSamplesCount = 0,
                lastSeenTimeStamp = 0,
                procUtilArray = null
            };
        }

        nvidia_gpu_utilization = new ProcessNvidiaGpuUtilization (pci_device);
#endif
    }

    private static bool check_nvml_success (Nvml.Return return_code, string warning_msg) {
        if (Nvml.Return.SUCCESS != return_code) {
            warning (warning_msg + ": %s", Nvml.error_string (return_code));

            return false;
        }

        return true;
    }

    /**
     * Set the GPU NVML handle from the bus ID
     */
    private void init_nv_device () {
        if (!initialized) {
            warning ("NVIDIA communication was not initialized, we should not be initializing the device");
            return;
        }
        if (!check_nvml_success (Nvml.device_get_handle_by_pci_bus_id (bus_id, &device),
                "Could not find the GPU: " + name)
        ) {
            // default to reading the only detected GPU data

            // Get the number of NVIDIA GPUs
            uint nvidia_gpu_count = uint.MAX;
            if (!check_nvml_success (Nvml.device_get_count (&nvidia_gpu_count),
                    "Failed to get NVIDIA GPU count")
            ) {
                return;
            } else if (nvidia_gpu_count == uint.MAX) {
                warning ("Could not read NVIDIA GPU count");
                return;
            } else if (nvidia_gpu_count == 0U) {
                warning ("Could not detect any NVIDIA GPU");
                return;
            } else if (nvidia_gpu_count > 1) {
                warning ("Could not get the data of the given NVIDIA GPU");
                return;
            }

            info ("Retrieving the GPU data of the only NVIDIA GPU instead");

            check_nvml_success (Nvml.device_get_handle_by_index (0, &device),
                "Failed to get NVIDIA GPU #0 handle");
        }
    }

    private void update_temperature () {
        if (device == null) { return; }

#if NVML_API_V13_OR_LATER
        var gpu_temperature = Nvml.Temperature () {
             version = Nvml.TEMPERATURE_V1,
             sensorType = Nvml.TemperatureSensors.TEMPERATURE_GPU
        };
        if (check_nvml_success (
                Nvml.device_get_temperature_v (device, &gpu_temperature),
                "Failed to get NVIDIA GPU " + name + " temperature")
        ) {
            temperature = gpu_temperature.temperature;
        }
#else
        uint gpu_temperature = 0;
        if (check_nvml_success (
                Nvml.device_get_temperature (device, Nvml.TemperatureSensors.TEMPERATURE_GPU, &gpu_temperature),
                "Failed to get NVIDIA GPU " + name + " temperature")
        ) {
            temperature = (int) gpu_temperature;
        }
#endif

        debug ("NVIDIA GPU %s temp is: %f", name, temperature);
    }

    private void update_memory_vram_used () {
        if (device == null) { return; }

        uint64 nvidia_memory_vram_used = 0;
        var memory = Nvml.MemoryV2 () { version = Nvml.MEMORY_V2 };

        if (check_nvml_success (Nvml.device_get_memory_info_v2 (device, &memory),
                "Failed to get NVIDIA GPU " + name + " VRAM usage")
        ) {
            nvidia_memory_vram_used = memory.used;
            // Total memory is read too
            nvidia_memory_vram_total = memory.total;
            debug ("NVIDIA GPU %s VRAM %" + uint64.FORMAT + " used on %" + uint64.FORMAT + " available", name,
                nvidia_memory_vram_used, nvidia_memory_vram_total);
        }

        memory_vram_used = (double) nvidia_memory_vram_used * 1000.0;
    }

    private void update_memory_vram_total () {
        memory_vram_total = (double) nvidia_memory_vram_total * 1000.0;
    }

    private void update_memory_percentage () {
        if (device == null) { return; }

        memory_percentage = (int) (Math.round ((memory_vram_used / memory_vram_total) * 100));
    }

    private void update_percentage () {
        if (device == null) { return; }

        var utilization = Nvml.Utilization ();

        if (check_nvml_success (Nvml.device_get_utilization_rates (device, &utilization),
                "Failed to get NVIDIA GPU " + name + " resources usage")
        ) {
            percentage = (int) utilization.gpu;
            // Memory usage is read too
            nvidia_fb_percentage = (int) utilization.memory;
            debug ("NVIDIA GPU %s %d%% resources usage", name, percentage);
            debug ("NVIDIA GPU %s %d%% memory bandwidth usage", name, nvidia_fb_percentage);
        }
    }

    private void update_fb_percentage () {
        fb_percentage = nvidia_fb_percentage;
    }

    private Nvml.ProcessesUtilizationInfo get_processes_utilization_info (uint64 last_seen_timestamp) {
        if (!initialized || device == null) {
            warning ("Cannot get GPU utilization for processes, as it has not be initialized");
            return processes_utilization_info;
        }

        processes_utilization_info.processSamplesCount = max_sample_size;
        processes_utilization_info.lastSeenTimeStamp = last_seen_timestamp;
        var result = Nvml.device_get_processes_utilization_info (device, &processes_utilization_info);
        if (Nvml.Return.SUCCESS == result) {
            debug ("There are %u running processes on %s GPU", processes_utilization_info.processSamplesCount, name);
        } else if (Nvml.Return.ERROR_INSUFFICIENT_SIZE == result) {
            max_sample_size = processes_utilization_info.processSamplesCount;
            processes_utilization_info.procUtilArray = new Nvml.ProcessUtilizationInfo[max_sample_size];

            return get_processes_utilization_info (last_seen_timestamp);
        } else if (Nvml.Return.ERROR_NOT_FOUND == result) {
            // We get "Not Found" when there is no process running on the GPU
            processes_utilization_info.processSamplesCount = max_sample_size;
            debug ("No running process on %s GPU\n", name);
        } else {
            check_nvml_success (result, "Failed to get processes usage for " + name);
        }

        return processes_utilization_info;
    }

    public void update () {
        update_temperature ();
        update_memory_vram_used ();
        update_memory_vram_total ();
        update_memory_percentage ();
        update_percentage ();
    }

    /// Get the GPU utilization of a given PID.
    /// Values are updated only if the update interval is elapsed since the last update
    public uint get_gpu_utilization (int update_interval, int pid) {
        if (nvidia_gpu_utilization.needs_update (update_interval)) {
            var processes_info = get_processes_utilization_info (nvidia_gpu_utilization.last_update_timestamp);
            nvidia_gpu_utilization.update_processes_info (processes_info);
        }

        return nvidia_gpu_utilization.read (pid);
    }
}
#endif /* NVIDIA_SUPPORT */
