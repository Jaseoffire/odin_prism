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
PRISM_VERSION_MAJOR      :: 0
PRISM_VERSION_MINOR      :: 18
PRISM_VERSION_PATCH      :: 4
PRISM_VERSION_PRERELEASE :: ""
PRISM_VERSION_BUILD      :: ""
PRISM_VERSION_STRING     :: "0.18.4"

