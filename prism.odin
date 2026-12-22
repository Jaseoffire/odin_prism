// SPDX-License-Identifier: MPL-2.0
package prism

import "core:c"

when ODIN_ARCH == .amd64 {
	when ODIN_OS == .Windows {
		foreign import lib "prism.lib"
	}
	when ODIN_OS == .Linux {
		foreign import lib "libprism.so"
	}
}

when ODIN_ARCH == .arm64 {
	when ODIN_OS == .Windows {
		foreign import lib "prism.lib"
	}
	when ODIN_OS == .Linux {
		foreign import lib "libprism.so"
	}
}
when ODIN_OS == .Darwin {
	foreign import lib "libprism.dylib"
}

Context                      :: struct {}
Backend                      :: struct {}
BackendId                    :: u64
Registry                     :: struct {}
RegistryBuilder              :: struct {}
AvailabilityCallback         :: proc "c" (userdata: rawptr, backend: BackendId, name: cstring, available: bool)
AvailabilityBaselineCallback :: proc "c" (userdata: rawptr)

Config :: struct {
	version:                        u8,
	registry:                       ^Registry,
	availability_callback:          AvailabilityCallback,
	availability_userdata:          rawptr,
	availability_poll_interval_ms:  u32,
	availability_debounce_samples:  u32,
	availability_backoff_max_ms:    u32,
	availability_auto_power_manage: bool,
	availability_baseline_callback: AvailabilityBaselineCallback,
}

Error :: enum i32 {
	OK                                    = 0,
	ERROR_NOT_INITIALIZED                 = 1,
	ERROR_INVALID_PARAM                   = 2,
	ERROR_NOT_IMPLEMENTED                 = 3,
	ERROR_NO_VOICES                       = 4,
	ERROR_VOICE_NOT_FOUND                 = 5,
	ERROR_SPEAK_FAILURE                   = 6,
	ERROR_MEMORY_FAILURE                  = 7,
	ERROR_RANGE_OUT_OF_BOUNDS             = 8,
	ERROR_INTERNAL                        = 9,
	ERROR_NOT_SPEAKING                    = 10,
	ERROR_NOT_PAUSED                      = 11,
	ERROR_ALREADY_PAUSED                  = 12,
	ERROR_INVALID_UTF8                    = 13,
	ERROR_INVALID_OPERATION               = 14,
	ERROR_ALREADY_INITIALIZED             = 15,
	ERROR_BACKEND_NOT_AVAILABLE           = 16,
	ERROR_UNKNOWN                         = 17,
	ERROR_INVALID_AUDIO_FORMAT            = 18,
	ERROR_INTERNAL_BACKEND_LIMIT_EXCEEDED = 19,
	ERROR_BACKEND_ENTERED_UNDEFINED_STATE = 20,
	ERROR_LIBRARY_LOAD_FAILED             = 21,
	ERROR_LIBRARY_INVALID                 = 22,
	ERROR_INCOMPATIBLE_ABI                = 23,
	ERROR_COUNT                           = 24,
}

AudioCallback :: proc "c" (userdata: rawptr, samples: ^f32, sample_count: c.size_t, channels: c.size_t, sample_rate: c.size_t)

BackendVTable :: struct {
	size:               c.size_t,
	create:             proc "c" (userdata: rawptr) -> rawptr,
	destroy:            proc "c" (instance: rawptr),
	is_supported:       proc "c" (instance: rawptr) -> bool,
	initialize:         proc "c" (instance: rawptr) -> Error,
	speak:              proc "c" (instance: rawptr, text: cstring, interrupt: bool) -> Error,
	speak_to_memory:    proc "c" (instance: rawptr, text: cstring, callback: AudioCallback, callback_userdata: rawptr) -> Error,
	braille:            proc "c" (instance: rawptr, text: cstring) -> Error,
	output:             proc "c" (instance: rawptr, text: cstring, interrupt: bool) -> Error,
	stop:               proc "c" (instance: rawptr) -> Error,
	pause:              proc "c" (instance: rawptr) -> Error,
	resume:             proc "c" (instance: rawptr) -> Error,
	is_speaking:        proc "c" (instance: rawptr, out_speaking: ^bool) -> Error,
	set_volume:         proc "c" (instance: rawptr, volume: f32) -> Error,
	get_volume:         proc "c" (instance: rawptr, out_volume: ^f32) -> Error,
	set_rate:           proc "c" (instance: rawptr, rate: f32) -> Error,
	get_rate:           proc "c" (instance: rawptr, out_rate: ^f32) -> Error,
	set_pitch:          proc "c" (instance: rawptr, pitch: f32) -> Error,
	get_pitch:          proc "c" (instance: rawptr, out_pitch: ^f32) -> Error,
	refresh_voices:     proc "c" (instance: rawptr) -> Error,
	count_voices:       proc "c" (instance: rawptr, out_count: ^c.size_t) -> Error,
	get_voice_name:     proc "c" (instance: rawptr, voice_id: c.size_t, out_name: ^cstring) -> Error,
	get_voice_language: proc "c" (instance: rawptr, voice_id: c.size_t, out_language: ^cstring) -> Error,
	set_voice:          proc "c" (instance: rawptr, voice_id: c.size_t) -> Error,
	get_voice:          proc "c" (instance: rawptr, out_voice_id: ^c.size_t) -> Error,
	get_channels:       proc "c" (instance: rawptr, out_channels: ^c.size_t) -> Error,
	get_sample_rate:    proc "c" (instance: rawptr, out_sample_rate: ^c.size_t) -> Error,
	get_bit_depth:      proc "c" (instance: rawptr, out_bit_depth: ^c.size_t) -> Error,
}

LogLevel :: enum i32 {
	TRACE = 0,
	DEBUG = 1,
	INFO  = 2,
	WARN  = 3,
	ERROR = 4,
	NONE  = 5,
}

LogCallback :: proc "c" (userdata: rawptr, level: LogLevel, source: cstring, message: cstring)

LogHandler :: struct {
	fn:       LogCallback,
	userdata: rawptr,
}

PluginServices :: struct {
	struct_size: u32,
	reserved:    u32,
	log:         proc "c" (self: ^PluginServices, level: LogLevel, message: cstring),
}

PluginInstanceContext :: struct {
	struct_size: u32,
	reserved:    u32,
	services:    ^PluginServices,
	userdata:    rawptr,
}

PluginHost :: struct {
	abi_version: u64,
	struct_size: u32,
	reserved:    u32,
	log:         proc "c" (self: ^PluginHost, level: LogLevel, message: cstring),
}

PluginBackend :: struct {
	abi_version:    u64,
	struct_size:    u32,
	reserved:       u32,
	name:           cstring,
	priority:       i32,
	features:       u64,
	vtable:         ^BackendVTable,
	userdata:       rawptr,
	plugin_version: u64,
}

PluginQueryFn :: proc "c" (host: ^PluginHost, index: c.size_t) -> ^PluginBackend

PRISM_CONFIG_VERSION :: 4

BackendFeature :: enum i32 {
	IS_SUPPORTED_AT_RUNTIME                      = 1,
	SUPPORTS_SPEAK                               = 4,
	SUPPORTS_SPEAK_TO_MEMORY                     = 8,
	SUPPORTS_BRAILLE                             = 16,
	SUPPORTS_OUTPUT                              = 32,
	SUPPORTS_IS_SPEAKING                         = 64,
	SUPPORTS_STOP                                = 128,
	SUPPORTS_PAUSE                               = 256,
	SUPPORTS_RESUME                              = 512,
	SUPPORTS_SET_VOLUME                          = 1024,
	SUPPORTS_GET_VOLUME                          = 2048,
	SUPPORTS_SET_RATE                            = 4096,
	SUPPORTS_GET_RATE                            = 8192,
	SUPPORTS_SET_PITCH                           = 16384,
	SUPPORTS_GET_PITCH                           = 32768,
	SUPPORTS_REFRESH_VOICES                      = 65536,
	SUPPORTS_COUNT_VOICES                        = 131072,
	SUPPORTS_GET_VOICE_NAME                      = 262144,
	SUPPORTS_GET_VOICE_LANGUAGE                  = 524288,
	SUPPORTS_GET_VOICE                           = 1048576,
	SUPPORTS_SET_VOICE                           = 2097152,
	SUPPORTS_GET_CHANNELS                        = 4194304,
	SUPPORTS_GET_SAMPLE_RATE                     = 8388608,
	SUPPORTS_GET_BIT_DEPTH                       = 16777216,
	PERFORMS_SILENCE_TRIMMING_ON_SPEAK           = 33554432,
	PERFORMS_SILENCE_TRIMMING_ON_SPEAK_TO_MEMORY = 67108864,
	SUPPORTS_SPEAK_SSML                          = 134217728,
	SUPPORTS_SPEAK_TO_MEMORY_SSML                = 268435456,
}

PRISM_BACKEND_IS_SCREEN_READER            :: (1<<56)
PRISM_BACKEND_IS_SPEECH_ENGINE            :: (1<<57)
PRISM_BACKEND_REQUIRES_EXPLICIT_SELECTION :: (1<<58)
PRISM_BACKEND_FEATURE_MAX_BIT             :: (1<<63)

@(default_calling_convention="c", link_prefix="prism_")
foreign lib {
	config_init                       :: proc() -> Config ---
	init                              :: proc(cfg: ^Config) -> ^Context ---
	shutdown                          :: proc(ctx: ^Context) ---
	availability_poll_pause           :: proc(ctx: ^Context) ---
	availability_poll_resume          :: proc(ctx: ^Context) ---
	availability_auto_power_supported :: proc() -> bool ---
	registry_count                    :: proc(ctx: ^Context) -> c.size_t ---
	registry_id_at                    :: proc(ctx: ^Context, index: c.size_t) -> BackendId ---
	registry_id                       :: proc(ctx: ^Context, name: cstring) -> BackendId ---
	registry_name                     :: proc(ctx: ^Context, id: BackendId) -> cstring ---
	registry_priority                 :: proc(ctx: ^Context, id: BackendId) -> i32 ---
	registry_exists                   :: proc(ctx: ^Context, id: BackendId) -> bool ---
	registry_get                      :: proc(ctx: ^Context, id: BackendId) -> ^Backend ---
	registry_create                   :: proc(ctx: ^Context, id: BackendId) -> ^Backend ---
	registry_create_best              :: proc(ctx: ^Context) -> ^Backend ---
	registry_acquire                  :: proc(ctx: ^Context, id: BackendId) -> ^Backend ---
	registry_acquire_best             :: proc(ctx: ^Context) -> ^Backend ---
	backend_free                      :: proc(backend: ^Backend) ---
	backend_name                      :: proc(backend: ^Backend) -> cstring ---
	backend_get_features              :: proc(backend: ^Backend) -> u64 ---
	backend_initialize                :: proc(backend: ^Backend) -> Error ---
	backend_speak                     :: proc(backend: ^Backend, text: cstring, interrupt: bool) -> Error ---
	backend_speak_to_memory           :: proc(backend: ^Backend, text: cstring, callback: AudioCallback, userdata: rawptr) -> Error ---
	backend_braille                   :: proc(backend: ^Backend, text: cstring) -> Error ---
	backend_output                    :: proc(backend: ^Backend, text: cstring, interrupt: bool) -> Error ---
	backend_stop                      :: proc(backend: ^Backend) -> Error ---
	backend_pause                     :: proc(backend: ^Backend) -> Error ---
	backend_resume                    :: proc(backend: ^Backend) -> Error ---
	backend_is_speaking               :: proc(backend: ^Backend, out_speaking: ^bool) -> Error ---
	backend_set_volume                :: proc(backend: ^Backend, volume: f32) -> Error ---
	backend_set_rate                  :: proc(backend: ^Backend, rate: f32) -> Error ---
	backend_set_pitch                 :: proc(backend: ^Backend, pitch: f32) -> Error ---
	backend_get_volume                :: proc(backend: ^Backend, out_volume: ^f32) -> Error ---
	backend_get_rate                  :: proc(backend: ^Backend, out_rate: ^f32) -> Error ---
	backend_get_pitch                 :: proc(backend: ^Backend, out_pitch: ^f32) -> Error ---
	backend_refresh_voices            :: proc(backend: ^Backend) -> Error ---
	backend_count_voices              :: proc(backend: ^Backend, out_count: ^c.size_t) -> Error ---
	backend_get_voice_name            :: proc(backend: ^Backend, voice_id: c.size_t, out_name: ^cstring) -> Error ---
	backend_get_voice_language        :: proc(backend: ^Backend, voice_id: c.size_t, out_language: ^cstring) -> Error ---
	backend_set_voice                 :: proc(backend: ^Backend, voice_id: c.size_t) -> Error ---
	backend_get_voice                 :: proc(backend: ^Backend, out_voice_id: ^c.size_t) -> Error ---
	backend_get_channels              :: proc(backend: ^Backend, out_channels: ^c.size_t) -> Error ---
	backend_get_sample_rate           :: proc(backend: ^Backend, out_sample_rate: ^c.size_t) -> Error ---
	backend_get_bit_depth             :: proc(backend: ^Backend, out_bit_depth: ^c.size_t) -> Error ---
	error_string                      :: proc(error: Error) -> cstring ---
	registry_builder_new              :: proc() -> ^RegistryBuilder ---
	registry_builder_add_backend      :: proc(builder: ^RegistryBuilder, name: cstring, priority: i32, features: u64, vtable: ^BackendVTable, userdata: rawptr, userdata_free: proc "c" (rawptr), out_id: ^BackendId) -> Error ---
	registry_builder_add_library      :: proc(builder: ^RegistryBuilder, path: cstring, priority_override: i32, out_count: ^c.size_t) -> Error ---
	registry_freeze                   :: proc(builder: ^RegistryBuilder) -> ^Registry ---
	registry_builder_free             :: proc(builder: ^RegistryBuilder) ---
	registry_retain                   :: proc(registry: ^Registry) -> ^Registry ---
	registry_release                  :: proc(registry: ^Registry) ---
	set_log_handler                   :: proc(handler: LogHandler) -> LogHandler ---
	set_log_level                     :: proc(level: LogLevel) -> LogLevel ---
	log                               :: proc(level: LogLevel, source: cstring, message: cstring) ---
	log_flush                         :: proc() ---
	log_shutdown                      :: proc() ---
	version                           :: proc() -> u32 ---
	version_string                    :: proc() -> cstring ---
}

