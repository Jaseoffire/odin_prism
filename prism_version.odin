// SPDX-License-Identifier: MPL-2.0
//
// GENERATED FILE - DO NOT EDIT.
// Produced by CMake from include/prism_version.h.in.
package prism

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

// NOLINTBEGIN(modernize-macro-to-enum)
PRISM_VERSION_MAJOR      :: 1
PRISM_VERSION_MINOR      :: 0
PRISM_VERSION_PATCH      :: 0
PRISM_VERSION_PRERELEASE :: "rc1"
PRISM_VERSION_BUILD      :: ""
PRISM_VERSION_STRING     :: "1.0.0-rc1"

