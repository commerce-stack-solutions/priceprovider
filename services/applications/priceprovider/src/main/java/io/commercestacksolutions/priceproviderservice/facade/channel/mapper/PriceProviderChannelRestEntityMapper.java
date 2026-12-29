package io.commercestacksolutions.priceproviderservice.facade.channel.mapper;

import io.commercestacksolutions.commons.mapper.RestResponseMappingContext;
import io.commercestacksolutions.corebusinessentities.dataaccess.channel.entity.ChannelEntity;
import io.commercestacksolutions.corebusinessentities.facade.channel.mapper.ChannelRestEntityMapper;
import io.commercestacksolutions.corebusinessentities.facade.channel.restentity.ChannelRestEntity;
import org.springframework.context.annotation.Primary;
import org.springframework.stereotype.Component;

/**
 * Price Provider extension of {@link ChannelRestEntityMapper} mapping the CDF-extended
 * {@code priceRepresentationMode} field onto REST responses (Open-Closed Principle).
 */
@Primary
@Component
public class PriceProviderChannelRestEntityMapper extends ChannelRestEntityMapper {

    @Override
    protected void convertExtensions(
            ChannelEntity source,
            ChannelRestEntity target,
            RestResponseMappingContext context) {
        target.setPriceRepresentationMode(source.getPriceRepresentationMode());
    }
}
