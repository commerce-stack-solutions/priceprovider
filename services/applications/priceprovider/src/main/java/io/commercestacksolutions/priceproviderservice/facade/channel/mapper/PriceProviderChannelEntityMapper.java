package io.commercestacksolutions.priceproviderservice.facade.channel.mapper;

import io.commercestacksolutions.commons.mapper.RestRequestMappingContext;
import io.commercestacksolutions.corebusinessentities.dataaccess.channel.entity.ChannelEntity;
import io.commercestacksolutions.corebusinessentities.facade.channel.mapper.ChannelEntityMapper;
import io.commercestacksolutions.corebusinessentities.facade.channel.restentity.ChannelRestEntity;
import io.commercestacksolutions.corebusinessentities.service.country.CountryService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.annotation.Primary;
import org.springframework.stereotype.Component;

/**
 * Price Provider extension of {@link ChannelEntityMapper} mapping the CDF-extended
 * {@code priceRepresentationMode} field (Open-Closed Principle).
 */
@Primary
@Component
public class PriceProviderChannelEntityMapper extends ChannelEntityMapper {

    @Autowired
    public PriceProviderChannelEntityMapper(CountryService countryService) {
        super(countryService);
    }

    @Override
    protected void convertExtensions(
            ChannelRestEntity source,
            ChannelEntity target,
            RestRequestMappingContext<String> context) {
        target.setPriceRepresentationMode(source.getPriceRepresentationMode());
    }
}
