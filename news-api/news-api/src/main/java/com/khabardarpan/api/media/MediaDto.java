package com.khabardarpan.api.media;

public record MediaDto(Long id, String url, String thumbUrl, String alt, String credit, Integer width, Integer height) {

    public static MediaDto from(Media m) {
        return m == null ? null
                : new MediaDto(m.getId(), m.getUrl(), m.getThumbUrl(), m.getAltText(), m.getCredit(),
                        m.getWidth(), m.getHeight());
    }
}
