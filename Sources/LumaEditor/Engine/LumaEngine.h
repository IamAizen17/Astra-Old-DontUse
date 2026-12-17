#ifndef LUMA_ENGINE_H
#define LUMA_ENGINE_H

#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

#define LUMA_ENGINE_ABI_VERSION 1u

typedef struct LumaEngineHandle LumaEngineHandle;
typedef uint64_t LumaTextureHandle;
typedef uint64_t LumaCancellationToken;

typedef enum LumaEngineStatus {
    LUMA_ENGINE_OK = 0,
    LUMA_ENGINE_INVALID_ARGUMENT = 1,
    LUMA_ENGINE_UNSUPPORTED = 2,
    LUMA_ENGINE_CANCELLED = 3,
    LUMA_ENGINE_INTERNAL_ERROR = 4
} LumaEngineStatus;

typedef struct LumaFrameMetadata {
    uint32_t width;
    uint32_t height;
    uint32_t pixel_format;
    uint32_t reserved;
    int64_t presentation_time_value;
    int32_t presentation_time_scale;
    int32_t reserved_time;
} LumaFrameMetadata;

uint32_t luma_engine_abi_version(void);
LumaEngineStatus luma_engine_frame_to_time(int64_t frame, int32_t frame_rate_numerator, int32_t frame_rate_denominator, int64_t *time_value, int32_t *time_scale);
LumaEngineHandle *luma_engine_create(void);
LumaEngineStatus luma_engine_open(LumaEngineHandle *engine, const char *file_url_utf8);
LumaEngineStatus luma_engine_seek(LumaEngineHandle *engine, int64_t time_value, int32_t time_scale, LumaCancellationToken cancellation);
LumaEngineStatus luma_engine_render(LumaEngineHandle *engine, LumaTextureHandle destination_texture, const LumaFrameMetadata *metadata, LumaCancellationToken cancellation);
LumaEngineStatus luma_engine_export(LumaEngineHandle *engine, const char *output_url_utf8, LumaCancellationToken cancellation);
void luma_engine_cancel(LumaEngineHandle *engine, LumaCancellationToken cancellation);
void luma_engine_destroy(LumaEngineHandle *engine);

#ifdef __cplusplus
}
#endif

#endif
