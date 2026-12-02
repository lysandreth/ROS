pragma Singleton
import QtQuick
import "../../../shared/Icons" as Symbols
import "ShellIconMap.mjs" as IconMap

// Shell roles and branded artwork. Interface glyphs belong to Kos.Icons.
// source() transports font references for legacy image-model consumers;
// BundledIcon/AppIcon resolve them as text, never SVG or platform fonts.
QtObject {
    id: registry
    readonly property var svg: ({
        "los-mark": '<svg xmlns="http://www.w3.org/2000/svg" viewBox="222 220 790 790" fill="#ff7844"><title>LOS</title><path d="M405 385 773 258Q833 237 879 273L909 299Q929 319 905 332L478 486Q426 505 414 556L387 698Q378 738 412 766L529 844Q561 868 601 852L756 785Q795 768 806 725L833 568Q840 533 869 519L928 497Q947 489 959 504Q968 515 964 531L929 755Q913 836 841 869L625 966Q538 1005 469 946L325 843Q254 797 263 712L292 520Q307 421 405 385Z"/><path d="m747 426 169-63q16-7 23 2 5 6 0 19l-23 62q-7 18-28 28l-168 67q-17 7-26-2-8-8-4-21l21-61q9-22 36-31Z"/></svg>',
        "kos-calendar": '<svg xmlns="http://www.w3.org/2000/svg" width="256" height="256" viewBox="0 0 128 128"><rect x="8" y="8" width="112" height="112" rx="26" fill="#fff"/><path d="M34 8h60c14.36 0 26 11.64 26 26v12H8V34C8 19.64 19.64 8 34 8Z" fill="#f4434e"/><path d="M37 20h54v5H37zm10 10h34v5H47z" fill="#fff"/><path d="M25 73c0-11 7-17 18-17s18 6 18 16c0 8-5 13-12 18l-11 8h23v10H24V98l19-15c5-4 7-7 7-11 0-4-3-7-7-7s-7 3-7 8Z" fill="#242426"/><path fill="#242426" fill-rule="evenodd" d="M86 55c12 0 19 6 19 15 0 6-3 10-8 12 6 2 10 6 10 13 0 10-8 16-21 16s-21-6-21-16c0-7 4-11 10-13-5-2-8-6-8-12 0-9 7-15 19-15Zm0 9c-5 0-8 3-8 7s3 7 8 7 8-3 8-7-3-7-8-7Zm0 23c-6 0-10 3-10 8s4 8 10 8 10-3 10-8-4-8-10-8Z"/></svg>',
        "kos-music": '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 128 128"><defs><linearGradient id="b" x1="0" y1="0" x2="1" y2="1"><stop stop-color="#ff5f8a"/><stop offset=".52" stop-color="#c64ce5"/><stop offset="1" stop-color="#6658ef"/></linearGradient></defs><rect x="10" y="10" width="108" height="108" rx="27" fill="url(#b)"/><path d="M52 39v47c-5-3-13-2-19 2-8 5-10 13-6 19s13 6 21 1c6-4 9-9 9-15V55l38-8v30c-5-3-13-2-19 2-8 5-10 13-6 19s13 6 21 1c6-4 9-9 9-15V27z" fill="white"/></svg>',
        "kos-weather": '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 128 128"><defs><linearGradient id="b" x1="0" y1="0" x2="0" y2="1"><stop stop-color="#5ca9ff"/><stop offset="1" stop-color="#5860ca"/></linearGradient></defs><rect x="10" y="10" width="108" height="108" rx="27" fill="url(#b)"/><circle cx="78" cy="48" r="25" fill="#ffd45e"/><path d="M31 94h63c13 0 20-8 20-18s-8-18-19-18c-4-15-16-23-31-23-18 0-32 13-34 30-10 1-17 7-17 15 0 8 7 14 18 14z" fill="#f8fbff"/><path d="M31 94h63c11 0 18-6 20-14-8 4-20 5-33 5H18c3 6 7 9 13 9z" fill="#dce7f4"/></svg>',
    })

    readonly property var raster: ({
        "default-cover": { type: "jpeg", data: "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" },
    })

    // ── 应用图标（项目自有 app，供 AppPresentationService 优先命中）──
    readonly property var appIcons: IconMap.appArtwork

    // data URI 按需拼一次就缓存：同一个图标名在多个位置复用时，
    // Image 拿到的是同一个字符串，Qt 的图片缓存因此能命中。
    readonly property var _encoded: ({})

    function has(name) {
        const key = resolveName(name)
        return Symbols.IconRegistry.has(key) || key === "placeholder-dot"
            || Object.prototype.hasOwnProperty.call(IconMap.artworkSources, key)
            || Object.prototype.hasOwnProperty.call(registry.svg, key)
            || Object.prototype.hasOwnProperty.call(registry.raster, key)
    }

    function source(name) {
        const key = resolveName(name)
        if (Symbols.IconRegistry.has(key)) return "kos-icon:" + key
        if (Object.prototype.hasOwnProperty.call(IconMap.artworkSources, key))
            return String(Qt.resolvedUrl(IconMap.artworkSources[key]))
        if (Object.prototype.hasOwnProperty.call(registry.raster, key)) {
            if (_encoded[key] === undefined)
                _encoded[key] = "data:image/" + registry.raster[key].type
                    + ";base64," + registry.raster[key].data
            return _encoded[key]
        }
        if (!Object.prototype.hasOwnProperty.call(registry.svg, key))
            return ""
        if (_encoded[key] === undefined)
            _encoded[key] = "data:image/svg+xml;utf8,"
                + encodeURIComponent(registry.svg[key])
        return _encoded[key]
    }

    // All feature-to-glyph choices live in ShellIconMap.mjs.
    readonly property var roles: IconMap.icons

    function resolveName(name) { return IconMap.resolve(name) }

    function roleName(role, state) {
        const name = IconMap.roleName(role, state)
        return has(name) ? name : "placeholder-dot"
    }

    // 项目自有应用（按 appId 命中）——返回空字符串表示"不归我管，走主题"。
    function appIconSource(appId) {
        const id = String(appId || "").toLowerCase()
        const keys = Object.keys(appIcons)
        for (let i = 0; i < keys.length; ++i) {
            if (id === keys[i] || id.indexOf(keys[i]) === 0
                || id.indexOf("." + keys[i]) >= 0)
                return source(appIcons[keys[i]])
        }
        return ""
    }
}
