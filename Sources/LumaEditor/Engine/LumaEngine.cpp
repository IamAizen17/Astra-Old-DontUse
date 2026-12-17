#include "LumaEngine.h"

#include <new>

struct LumaEngineHandle {};

extern "C" uint32_t luma_engine_abi_version(void) {
    return LUMA_ENGINE_ABI_VERSION;
}

extern "C" LumaEngineHandle *luma_engine_create(void) {
    return new (std::nothrow) LumaEngineHandle();
}

extern "C" LumaEngineStatus luma_engine_open(LumaEngineHandle *engine, const char *file_url_utf8) {
    if (engine == nullptr || file_url_utf8 == nullptr || file_url_utf8[0] == '\0') {
        return LUMA_ENGINE_INVALID_ARGUMENT;
    }
    return LUMA_ENGINE_UNSUPPORTED;
}

extern "C" LumaEngineStatus luma_engine_seek(LumaEngineHandle *engine, int64_t time_value, int32_t time_scale, LumaCancellationToken cancellation) {
    (void)time_value;
    (void)cancellation;
    if (engine == nullptr || time_scale <= 0) return LUMA_ENGINE_INVALID_ARGUMENT;
    return LUMA_ENGINE_UNSUPPORTED;
}

extern "C" LumaEngineStatus luma_engine_render(LumaEngineHandle *engine, LumaTextureHandle destination_texture, const LumaFrameMetadata *metadata, LumaCancellationToken cancellation) {
    (void)cancellation;
    if (engine == nullptr || destination_texture == 0 || metadata == nullptr || metadata->width == 0 || metadata->height == 0) {
        return LUMA_ENGINE_INVALID_ARGUMENT;
    }
    return LUMA_ENGINE_UNSUPPORTED;
}

extern "C" LumaEngineStatus luma_engine_export(LumaEngineHandle *engine, const char *output_url_utf8, LumaCancellationToken cancellation) {
    (void)cancellation;
    if (engine == nullptr || output_url_utf8 == nullptr || output_url_utf8[0] == '\0') {
        return LUMA_ENGINE_INVALID_ARGUMENT;
    }
    return LUMA_ENGINE_UNSUPPORTED;
}

extern "C" void luma_engine_cancel(LumaEngineHandle *engine, LumaCancellationToken cancellation) {
    (void)engine;
    (void)cancellation;
}

extern "C" void luma_engine_destroy(LumaEngineHandle *engine) {
    delete engine;
}
