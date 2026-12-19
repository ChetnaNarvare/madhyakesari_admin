package com.khabardarpan.api.common;

import com.khabardarpan.api.media.Media;

public record ImageDto(String url, String thumbUrl, String alt, String caption, String credit,
                       Integer width, Integer height) {

    public static ImageDto from(Media m) {
        if (m == null) return null;
        return new ImageDto(m.getUrl(), m.getThumbUrl(), m.getAltText(), m.getCaption(), m.getCredit(),
                m.getWidth(), m.getHeight());
    }
}
