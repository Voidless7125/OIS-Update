/*
 * websockets_shim.c
 *
 * 32-bit MSVC ABI shim exporting the 14 functions imported by
 * Objects in Space's libcocos2d.dll (Cocos2d-x 3.15.1, built against
 * libwebsockets 2.1.0), backed by static libwebsockets v5.1.0.
 *
 * Verified against ois.exe and ois_server.exe (1.0.8):
 *   - Neither executable imports any WebSocket / SocketIO symbols from
 *     libcocos2d.dll, nor references websockets.dll / libssl / libcrypto.
 *   - libcocos2d.dll only imports these 14 functions because Cocos2d-x
 *     3.15.1 was compiled with network::WebSocket enabled.
 *
 * Building libwebsockets v5.1.0 statically with LWS_WITH_SSL=OFF lets us
 * ship a single modern MSVC x86 websockets.dll without OpenSSL 1.1.1.
 *
 * The 3 struct-taking calls (lws_create_context, lws_create_vhost,
 * lws_client_connect_via_info) intentionally refuse to interpret the
 * incompatible 2.1.0 struct layouts and return NULL safely.
 */

#include <stddef.h>
#include <libwebsockets.h>

#ifdef _WIN32
#  define SHIM_EXPORT __declspec(dllexport)
#else
#  define SHIM_EXPORT
#endif

SHIM_EXPORT void ois_lws_set_log_level(int level, void (*log_emit_function)(int level, const char *line)) {
    lws_set_log_level(level, log_emit_function);
}

SHIM_EXPORT struct lws_context *ois_lws_create_context(const void *info_2_1) {
    (void)info_2_1;
    return NULL;
}

SHIM_EXPORT void ois_lws_context_destroy(struct lws_context *context) {
    if (context) {
        lws_context_destroy(context);
    }
}

SHIM_EXPORT struct lws_vhost *ois_lws_create_vhost(struct lws_context *context, const void *info_2_1) {
    (void)context;
    (void)info_2_1;
    return NULL;
}

SHIM_EXPORT struct lws *ois_lws_client_connect_via_info(const void *ccinfo_2_1) {
    (void)ccinfo_2_1;
    return NULL;
}

SHIM_EXPORT int ois_lws_service(struct lws_context *context, int timeout_ms) {
    if (!context) {
        return -1;
    }
    return lws_service(context, timeout_ms);
}

SHIM_EXPORT const struct lws_protocols *ois_lws_get_protocol(struct lws *wsi) {
    if (!wsi) {
        return NULL;
    }
    return lws_get_protocol(wsi);
}

SHIM_EXPORT int ois_lws_write(struct lws *wsi, unsigned char *buf, size_t len, enum lws_write_protocol protocol) {
    if (!wsi || !buf) {
        return -1;
    }
    return lws_write(wsi, buf, len, protocol);
}

SHIM_EXPORT int ois_lws_callback_on_writable(struct lws *wsi) {
    if (!wsi) {
        return -1;
    }
    return lws_callback_on_writable(wsi);
}

SHIM_EXPORT size_t ois_lws_remaining_packet_payload(struct lws *wsi) {
    if (!wsi) {
        return 0;
    }
    return lws_remaining_packet_payload(wsi);
}

SHIM_EXPORT void *ois_lws_wsi_user(struct lws *wsi) {
    if (!wsi) {
        return NULL;
    }
    return lws_wsi_user(wsi);
}

SHIM_EXPORT int ois_lws_is_final_fragment(struct lws *wsi) {
    if (!wsi) {
        return 0;
    }
    return lws_is_final_fragment(wsi);
}

SHIM_EXPORT int ois_lws_frame_is_binary(struct lws *wsi) {
    if (!wsi) {
        return 0;
    }
    return lws_frame_is_binary(wsi);
}

SHIM_EXPORT int ois_lws_extension_callback_pm_deflate(
    struct lws_context *context,
    const struct lws_extension *ext,
    struct lws *wsi,
    enum lws_extension_callback_reasons reason,
    void *user,
    void *in,
    size_t len
) {
    (void)context;
    (void)ext;
    (void)wsi;
    (void)reason;
    (void)user;
    (void)in;
    (void)len;
    return 0;
}
