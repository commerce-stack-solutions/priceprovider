package io.commercestacksolutions.priceproviderservice.web.controller;

import io.commercestacksolutions.commons.service.setup.SelectiveDataImportManager;
import io.commercestacksolutions.priceproviderservice.config.TestSecurityConfig;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.context.annotation.Import;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.test.web.servlet.MockMvc;

import java.util.List;

import static org.hamcrest.Matchers.contains;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

/**
 * Integration tests for Price Provider's {@code ServiceInitializationController}
 * extending {@code BaseServiceInitializationController} in async mode.
 */
@Import(TestSecurityConfig.class)
@SpringBootTest
@ActiveProfiles("test")
@AutoConfigureMockMvc
class ServiceInitializationControllerIntegrationTest {

    @Autowired
    private MockMvc mockMvc;

    @MockitoBean
    private SelectiveDataImportManager dataImportManager;

    @Test
    void previewReturnsDataFilesAndDirectories() throws Exception {
        when(dataImportManager.getEssentialDataFiles()).thenReturn(List.of("Currency.0010.json"));
        when(dataImportManager.getSampleDataFiles()).thenReturn(List.of("Channel.0010.json"));
        when(dataImportManager.getEssentialDataDirectory()).thenReturn("initialize/essential/");
        when(dataImportManager.getSampleDataDirectory()).thenReturn("initialize/sample/");

        mockMvc.perform(get("/admin/api/service-initialization/preview"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.essentialFiles", contains("Currency.0010.json")))
                .andExpect(jsonPath("$.sampleFiles", contains("Channel.0010.json")))
                .andExpect(jsonPath("$.essentialDataDirectory").value("initialize/essential/"))
                .andExpect(jsonPath("$.sampleDataDirectory").value("initialize/sample/"));
    }

    @Test
    void loadRejectsEmptySelectionWith400() throws Exception {
        mockMvc.perform(post("/admin/api/service-initialization/load"))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.status").value("error"));
    }

    @Test
    void loadStartsAsyncImportAndReturns201Accepted() throws Exception {
        mockMvc.perform(post("/admin/api/service-initialization/load")
                        .param("essential", "true")
                        .param("sample", "false"))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.status").value("accepted"));

        verify(dataImportManager).loadDataAsync(true, false);
    }
}
