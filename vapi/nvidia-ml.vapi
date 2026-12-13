[CCode (cheader_filename = "nvml.h")]
namespace Nvml {
    /*****************/
    /*    CONSTS     */
    /*****************/
    [CCode (cprefix = "NVML_")]
    const int API_VERSION;

    [CCode (cprefix = "NVML_")]
    const int DEVICE_PCI_BUS_ID_BUFFER_SIZE;

    [CCode (cprefix = "NVML_")]
    const int DEVICE_PCI_BUS_ID_BUFFER_V2_SIZE;

    [CCode (cname = "nvmlTemperature_v1")]
    const uint TEMPERATURE_V1;

    [CCode (cname = "nvmlMemory_v2")]
    const uint MEMORY_V2;

    [CCode (cname = "nvmlProcessesUtilizationInfo_v1")]
    const uint PROCESS_UTILISATION_UTILIZATION_V1;
    

    /*****************/
    /*     ENUMS     */
    /*****************/
    /// Return values for NVML API calls.
    [CCode (cname = "nvmlReturn_t", cprefix = "NVML_", has_type_id = false)]
    public enum Return
    {
        // cppcheck-suppress *
        SUCCESS = 0,                          //!< The operation was successful
        ERROR_UNINITIALIZED = 1,              //!< NVML was not first initialized with nvmlInit()
        ERROR_INVALID_ARGUMENT = 2,           //!< A supplied argument is invalid
        ERROR_NOT_SUPPORTED = 3,              //!< The requested operation is not available on target device
        ERROR_NO_PERMISSION = 4,              //!< The current user does not have permission for operation
        ERROR_ALREADY_INITIALIZED = 5,        //!< Deprecated: Multiple initializations are now allowed through ref counting
        ERROR_NOT_FOUND = 6,                  //!< A query to find an object was unsuccessful
        ERROR_INSUFFICIENT_SIZE = 7,          //!< An input argument is not large enough
        ERROR_INSUFFICIENT_POWER = 8,         //!< A device's external power cables are not properly attached
        ERROR_DRIVER_NOT_LOADED = 9,          //!< NVIDIA driver is not loaded
        ERROR_TIMEOUT = 10,                   //!< User provided timeout passed
        ERROR_IRQ_ISSUE = 11,                 //!< NVIDIA Kernel detected an interrupt issue with a GPU
        ERROR_LIBRARY_NOT_FOUND = 12,         //!< NVML Shared Library couldn't be found or loaded
        ERROR_FUNCTION_NOT_FOUND = 13,        //!< Local version of NVML doesn't implement this function
        ERROR_CORRUPTED_INFOROM = 14,         //!< infoROM is corrupted
        ERROR_GPU_IS_LOST = 15,               //!< The GPU has fallen off the bus or has otherwise become inaccessible
        ERROR_RESET_REQUIRED = 16,            //!< The GPU requires a reset before it can be used again
        ERROR_OPERATING_SYSTEM = 17,          //!< The GPU control device has been blocked by the operating system/cgroups
        ERROR_LIB_RM_VERSION_MISMATCH = 18,   //!< RM detects a driver/library version mismatch
        ERROR_IN_USE = 19,                    //!< An operation cannot be performed because the GPU is currently in use
        ERROR_MEMORY = 20,                    //!< Insufficient memory
        ERROR_NO_DATA = 21,                   //!< No data
        ERROR_VGPU_ECC_NOT_SUPPORTED = 22,    //!< The requested vgpu operation is not available on target device, becasue ECC is enabled
        ERROR_INSUFFICIENT_RESOURCES = 23,    //!< Ran out of critical resources, other than memory
        ERROR_FREQ_NOT_SUPPORTED = 24,        //!< Ran out of critical resources, other than memory
        ERROR_ARGUMENT_VERSION_MISMATCH = 25, //!< The provided version is invalid/unsupported
        ERROR_DEPRECATED  = 26,               //!< The requested functionality has been deprecated
        ERROR_NOT_READY = 27,                 //!< The system is not ready for the request
        ERROR_GPU_NOT_FOUND = 28,             //!< No GPUs were found
        ERROR_INVALID_STATE = 29,             //!< Resource not in correct state to perform requested operation
        ERROR_RESET_TYPE_NOT_SUPPORTED = 30,       //!< Reset not supported for given device/parameters
        ERROR_UNKNOWN = 999                   //!< An internal driver error occurred
    }

    [CCode (cname = "nvmlTemperatureSensors_t", cprefix = "NVML_", has_type_id = false)]
    public enum TemperatureSensors {
        TEMPERATURE_GPU = 0,
        // Keep this last
        TEMPERATURE_COUNT
    }

    /*****************/
    /*    STRUCTS    */
    /*****************/
    [CCode (cname = "nvmlUnit_t", has_type_id = false)]
    public struct Unit {}

    [CCode (cname = "struct nvmlDevice_st", has_type_id = false)]
    public struct Device {}

    /**
    * PCI information about a GPU device.
    */
    [CCode (cname = "nvmlPciInfo_t", has_type_id = false)]
    public struct PciInfo {
        char busIdLegacy[DEVICE_PCI_BUS_ID_BUFFER_V2_SIZE];
        uint domain;
        uint bus;
        uint device;
        uint pciDeviceId;

        // Added in NVML 2.285 API
        uint pciSubSystemId;

        char busId[DEVICE_PCI_BUS_ID_BUFFER_SIZE]; //!< The tuple domain:bus:device.function PCI identifier (& NULL terminator)
    }

    /// For NVML 13 or later
    [CCode (cname = "nvmlTemperature_t")]
    public struct Temperature {
        public uint version;                    // INPUT: Must be set to a constant value defined in the header
        public TemperatureSensors sensorType;   // INPUT: The sensor type we want the temperature of
        public int temperature;                 // OUTPUT
    }

    [CCode (cname = "nvmlMemory_t", has_type_id = false)]
    public struct Memory {
        public uint64 total;
        public uint64 free;
        public uint64 used;
    }

    [CCode (cname = "nvmlMemory_v2_t", has_type_id = false)]
    public struct MemoryV2 {
        public uint version;    // INPUT: Constant value define in the header
        public uint64 total;    // OUTPUT
        public uint64 reserved; // OUTPUT
        public uint64 free;     // OUTPUT
        public uint64 used;     // OUTPUT
    }

    [CCode (cname = "nvmlUtilization_t", has_type_id = false)]
    public struct Utilization {
        uint gpu;   // Percent of time over the past sample period during which one or more kernels was executing on the GPU
        uint memory;// Percent of time over the past sample period during which global (device) memory was being read or written
    }

    /**
    * Store utilization value and process Id -- version 1
    */
    [CCode (cname = "nvmlProcessUtilizationInfo_v1_t", has_type_id = false)]
    public struct ProcessUtilizationInfo {
        uint64  timeStamp;  // CPU Timestamp in microseconds at which the samples were recorded
        uint    pid;        // PID of process
        uint    smUtil;     // SM (3D/Compute) utilization %
        uint    memUtil;    // Frame Buffer Memory utilization %
        uint    encUtil;    // Encoder utilization %
        uint    decUtil;    // Decoder utilization %
        uint    jpgUtil;    // Jpeg utilization %
        uint    ofaUtil;    // Ofa utilization %
    }

    /**
    * Store utilization value and process Id -- version 1
    */
    [CCode (cname = "nvmlProcessesUtilizationInfo_t", has_type_id = false)]
    public struct ProcessesUtilizationInfo {
        uint version;               // INPUT: Constant value define in the header
        uint processSamplesCount;   // INPUT/OUTPUT: Caller-supplied array size, and returns number of processes running
        uint64 lastSeenTimeStamp;   // INPUT: Return only samples with timestamp greater than lastSeenTimeStamp
        ProcessUtilizationInfo *procUtilArray;  // The array (allocated by caller) of the utilization of GPU components
    }

    /**
    * Describes accounting statistics of a process for its whole lifetime.
    */
    [CCode (cname = "nvmlAccountingStats_t", has_type_id = false)]    
    public struct AccountingStats {
        uint gpuUtilization;    // Percent of time during which one or more kernels was executing on the GPU.
        uint memoryUtilization; // Percent of time during which global (device) memory was being read or written.
        uint64 maxMemoryUsage;  // Maximum total memory in bytes that was ever allocated by the process.
        uint64 time;            // Amount of time in ms during which the compute context was active. The time is 
                                    // reported as 0 if the process is not terminated
        uint64 startTime;       // CPU Timestamp in usec representing start time for the process
        uint isRunning;         // Flag to represent if the process is running (1 for running, 0 for terminated)
        uint reserved[5];       // Reserved for future use
    }

    /*****************/
    /*   FUNCTIONS   */
    /*****************/
    [CCode (cname = "nvmlErrorString")]
    public static char* error_string (Return result);

    [CCode (cname = "nvmlInit")]
    public static Return init ();

    /**
     * Retrieves the number of units in the system.
     */
    [CCode (cname = "nvmlDeviceGetCount")]
    public static Return device_get_count (
        uint *deviceCount
    );

    /**
     * Retrieves the number of units in the system.
     * For S-class products.
     */
    [CCode (cname = "nvmlUnitGetCount")]
    public static Return unit_get_count (
        uint *unitCount
    );
    
    /**
     * Retrieves the NVML device handle by its index.
     */
    [CCode (cname = "nvmlDeviceGetHandleByIndex")]
    public static Return device_get_handle_by_index (
        uint index,
        Device **device
    );
    
    /**
     * Retrieves the NVML device handle by its PCI bus ID.
     */
    [CCode (cname = "nvmlDeviceGetHandleByPciBusId")]
    public static Return device_get_handle_by_pci_bus_id (
        char *pci_bus_id,
        Device **device
    );

    /**
     * Retrieves the PCI info for the given device.
     */
    [CCode (cname = "nvmlDeviceGetPciInfo_v3")]
    public static Return device_get_pci_info_v3 (
        Device *device,
        PciInfo *pci
    );

#if NVML_API_V13_OR_LATER
    /**
     * Retrieves the current temperature readings (in degrees C) for the given device.
     * For NVML 13 or later
     */
    [CCode (cname = "nvmlDeviceGetTemperatureV")]
    public static Return device_get_temperature_v (
        Device *device,
        Temperature *temperature
   );
// This function is deprecated in v13 and removed later
#else
    /**
     * Retrieves the current temperature for the given device, in degrees C.
     * Deprecated in NVML 13, use nvml_device_get_temperature_v instead
     */
    [CCode (cname = "nvmlDeviceGetTemperature")]
    public static Return device_get_temperature (
        Device *device,
        TemperatureSensors sensorType,
        uint *temperature
   );
#endif

    /**
     * Retrieves the temperature readings for the unit, in degrees C.
     * For S-class products.
     *
     * Depending on the product, readings may be available for intake (type=0), exhaust (type=1) and board (type=2).
     */
    [CCode (cname = "nvmlUnitGetTemperature")]
    public static Return unit_get_temperature (
        Unit *unit,
        uint type,
        uint *temp
    );

    /**
     * Retrieves the amount of used, free, reserved and total memory available on the device, in bytes.
     * The reserved amount is supported on version 2 only.
     */
    [CCode (cname = "nvmlDeviceGetMemoryInfo")]
    public static Return device_get_memory_info (
        Device *device,
        Memory *memory
    );

    /**
     * Accounts separately for reserved memory and includes it in the used memory amount.
     */
    [CCode (cname = "nvmlDeviceGetMemoryInfo_v2")]
    public static Return device_get_memory_info_v2 (
        Device *device,
        MemoryV2 *memory
    );

    /**
     * Retrieves the current utilization rates for the device's major subsystems.
     * For Fermi or newer fully supported devices.
     */
    [CCode (cname = "nvmlDeviceGetUtilizationRates")]
    public static Return device_get_utilization_rates (
        Device *device,
        Utilization *utilization
    );

    /**
     * Retrieves the recent utilization and process ID for all running processes
     * For Maxwell or newer fully supported devices.
     *
     * One utilization sample is returned per process running that had some utilization during the last sample period.
     *
     * The caller should allocate a buffer of processSamplesCount elements. If the buffer is too small, the API will
     * return a NVML_ERROR_INSUFFICIENT_SIZE, with the recommended minimal buffer size being
     * processesUtilInfo.processSamplesCount. The caller should invoke the function again with a correctly sized buffer.
     *
     * Set processesUtilInfo.lastSeenTimeStamp to 0 to read utilization based on all the samples maintained by the
     * driver's internal sample buffer. Otherwise, set it to the previous query time-stamp.
     *
     * @param device            The identifier of the target device
     * @param processesUtilInfo Pointer to the caller-provided structure of nvmlProcessesUtilizationInfo_t.
     */
    [CCode (cname = "nvmlDeviceGetProcessesUtilizationInfo")]
    public static Return device_get_processes_utilization_info (
        Device *device,
        ProcessesUtilizationInfo *processesUtilInfo
    );

}
