#include "RIP/PCH.h"

using namespace std::literals;

SKSEPluginInfo(
    .Version = REL::Version{ RIP_VERSION_MAJOR, RIP_VERSION_MINOR, RIP_VERSION_PATCH, 0 },
    .Name = "ResurrectInPlace"sv,
    .Author = "Resurrect in Place contributors"sv,
    .SupportEmail = ""sv,
    .StructCompatibility = SKSE::StructCompatibility::Independent,
    .RuntimeCompatibility = SKSE::VersionIndependence::AddressLibrary,
    .MinimumSKSEVersion = REL::Version{ 2, 0, 20, 0 }
)
