package io.commercestacksolutions.priceproviderservice.web.controller;

import io.commercestacksolutions.corebusinessentities.dataaccess.channel.ChannelEntityRepository;
import io.commercestacksolutions.priceproviderservice.config.TestSecurityConfig;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.context.annotation.Import;
import org.springframework.http.MediaType;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;

import static org.hamcrest.Matchers.containsInAnyOrder;
import static org.hamcrest.Matchers.hasItem;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.patch;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

/**
 * End-to-end integration tests for Price Provider's CDF-extended Channel entity:
 * verifies {@code @MetaDynamicEnum(beanTypeName = ...)}, OCP mapper extensions
 * ({@code PriceProviderChannelEntityMapper} / {@code PriceProviderChannelRestEntityMapper}),
 * {@code ChannelValidPriceRepresentationModeTypeRule}, JSON Patch, and query filtering.
 */
@Import(TestSecurityConfig.class)
@SpringBootTest
@ActiveProfiles("test")
@AutoConfigureMockMvc
class ChannelControllerIntegrationTest {

    private static final String TEST_CHANNEL_ID = "it-channel-prm-test";

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private ChannelEntityRepository channelRepository;

    @AfterEach
    void cleanUp() {
        channelRepository.findById(TEST_CHANNEL_ID).ifPresent(channelRepository::delete);
    }

    @Test
    void metaExposesDynamicEnumValuesAndMandatoryPriceRepresentationMode() throws Exception {
        mockMvc.perform(get("/admin/api/channels/$meta"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.mandatoryFields", hasItem("priceRepresentationMode")))
                .andExpect(jsonPath("$.enumValues.priceRepresentationMode",
                        containsInAnyOrder("FORCE_GROSS", "FORCE_NET", "GROSS_ONLY", "NET_ONLY")));
    }

    @Test
    void createPatchAndFilterChannelWithPriceRepresentationMode() throws Exception {
        mockMvc.perform(post("/admin/api/channels/create")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {
                                  "id": "%s",
                                  "allowedCountryRefs": [],
                                  "priceRepresentationMode": "FORCE_NET"
                                }
                                """.formatted(TEST_CHANNEL_ID)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.id").value(TEST_CHANNEL_ID))
                .andExpect(jsonPath("$.priceRepresentationMode").value("FORCE_NET"));

        mockMvc.perform(patch("/admin/api/channels/{id}", TEST_CHANNEL_ID)
                        .contentType("application/json-patch+json")
                        .content("""
                                [{"op": "replace", "path": "/priceRepresentationMode", "value": "GROSS_ONLY"}]
                                """))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.priceRepresentationMode").value("GROSS_ONLY"));

        mockMvc.perform(get("/admin/api/channels")
                        .param("q", "id:" + TEST_CHANNEL_ID + " AND priceRepresentationMode:GROSS_ONLY")
                        .param("$expand", "$meta"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.items[0].id").value(TEST_CHANNEL_ID))
                .andExpect(jsonPath("$.items[0].priceRepresentationMode").value("GROSS_ONLY"))
                .andExpect(jsonPath("$.$meta.enumValues.priceRepresentationMode", hasItem("GROSS_ONLY")));
    }

    @Test
    void createRejectsUnknownPriceRepresentationMode() throws Exception {
        mockMvc.perform(post("/admin/api/channels/create")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {
                                  "id": "%s",
                                  "allowedCountryRefs": [],
                                  "priceRepresentationMode": "UNKNOWN_MODE"
                                }
                                """.formatted(TEST_CHANNEL_ID)))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.$messages[0].fields", hasItem("priceRepresentationMode")));
    }
}
