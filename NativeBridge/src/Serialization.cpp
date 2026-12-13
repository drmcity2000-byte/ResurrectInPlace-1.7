#include "RIP/Serialization.h"
#include "RIP/Runtime.h"

#include <SKSE/SKSE.h>

namespace
{
    constexpr std::uint32_t FourCC(char a, char b, char c, char d) noexcept
    {
        return static_cast<std::uint32_t>(static_cast<unsigned char>(a)) |
            (static_cast<std::uint32_t>(static_cast<unsigned char>(b)) << 8U) |
            (static_cast<std::uint32_t>(static_cast<unsigned char>(c)) << 16U) |
            (static_cast<std::uint32_t>(static_cast<unsigned char>(d)) << 24U);
    }
    constexpr std::uint32_t kSerializationID = FourCC('R', 'I', 'P', '7');
    constexpr std::uint32_t kStateRecordType = FourCC('R', 'I', 'P', 'S');
    constexpr std::uint32_t kStateRecordVersion = 1;

    void SaveCallback(SKSE::SerializationInterface* serialization)
    {
        if (serialization) {
            if (!RIP::SaveState(serialization)) {
                SKSE::log::error("Failed to write RIP 1.7 co-save state.");
            }
        }
    }

    void LoadCallback(SKSE::SerializationInterface* serialization)
    {
        RIP::LoadState(serialization);
    }

    void RevertCallback(SKSE::SerializationInterface*)
    {
        RIP::OnRevert();
    }
}

namespace RIP::Serialization
{
    bool Install()
    {
        auto* serialization = SKSE::GetSerializationInterface();
        if (!serialization) {
            SKSE::log::critical("SKSE serialization interface unavailable.");
            return false;
        }
        serialization->SetUniqueID(kSerializationID);
        serialization->SetSaveCallback(SaveCallback);
        serialization->SetLoadCallback(LoadCallback);
        serialization->SetRevertCallback(RevertCallback);
        SKSE::log::info("RIP 1.7 SKSE co-save serialization registered.");
        return true;
    }
}
