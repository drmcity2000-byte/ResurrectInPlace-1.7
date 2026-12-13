#include "RIP/PCH.h"

#include "RIP/DamageHook.h"
#include "RIP/Papyrus.h"
#include "RIP/Runtime.h"
#include "RIP/Serialization.h"

#include <spdlog/sinks/basic_file_sink.h>

namespace
{
    bool InitializeLogging()
    {
        try {
            auto path = SKSE::log::log_directory();
            if (!path) {
                return false;
            }
            *path /= "ResurrectInPlace.log";
            auto sink = std::make_shared<spdlog::sinks::basic_file_sink_mt>(path->string(), true);
            auto logger = std::make_shared<spdlog::logger>("ResurrectInPlace", std::move(sink));
            logger->set_level(spdlog::level::info);
            logger->flush_on(spdlog::level::info);
            spdlog::set_default_logger(std::move(logger));
            return true;
        } catch (const spdlog::spdlog_ex& error) {
            SKSE::log::critical("Could not initialize RIP log: {}", error.what());
            return false;
        }
    }

    void MessageHandler(SKSE::MessagingInterface::Message* message)
    {
        if (!message) {
            return;
        }
        switch (message->type) {
        case SKSE::MessagingInterface::kDataLoaded:
            RIP::OnDataLoaded();
            break;
        case SKSE::MessagingInterface::kNewGame:
            RIP::OnNewGame();
            break;
        case SKSE::MessagingInterface::kPreLoadGame:
            RIP::OnPreLoadGame();
            break;
        case SKSE::MessagingInterface::kPostLoadGame:
            RIP::OnPostLoadGame();
            break;
        case SKSE::MessagingInterface::kDeleteGame:
            RIP::OnRevert();
            break;
        default:
            break;
        }
    }
}

SKSEPluginLoad(const SKSE::LoadInterface* skse)
{
    SKSE::Init(skse);
    if (!InitializeLogging()) {
        return false;
    }

    SKSE::log::info("Resurrect in Place native bridge v1.7.0 loading.");

    if (!RIP::InstallRuntime()) {
        SKSE::log::critical("RIP 1.7 native bridge refused unsupported Skyrim runtime.");
        return false;
    }

    const auto papyrus = SKSE::GetPapyrusInterface();
    if (!papyrus || !papyrus->Register(RIP::Papyrus::Register)) {
        SKSE::log::critical("Could not register RIP 1.7 Papyrus native functions.");
        return false;
    }

    if (!RIP::Serialization::Install()) {
        return false;
    }

    if (!RIP::DamageHook::Install()) {
        SKSE::log::critical("RIP 1.7 damage hooks could not be installed.");
        return false;
    }

    const auto messaging = SKSE::GetMessagingInterface();
    if (!messaging || !messaging->RegisterListener(MessageHandler)) {
        SKSE::log::critical("Could not register RIP 1.7 SKSE message listener.");
        return false;
    }

    SKSE::log::info("Resurrect in Place 1.7 native bridge loaded.");
    return true;
}
