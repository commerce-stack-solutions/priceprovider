package io.commercestacksolutions.priceproviderservice.web.controller.adminapi;

import io.commercestacksolutions.commons.service.setup.SelectiveDataImportManager;
import io.commercestacksolutions.coreserviceapp.web.controller.adminapi.BaseServiceInitializationController;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;
import java.util.Map;

/**
 * Asynchronous Service Data Initialization API for Price Provider Service,
 * extending {@link BaseServiceInitializationController} from {@code :coreserviceapp}.
 */
@RestController
@RequestMapping("/admin/api/service-initialization")
public class ServiceInitializationController extends BaseServiceInitializationController {

    private final SelectiveDataImportManager dataImportManager;

    @Autowired
    public ServiceInitializationController(SelectiveDataImportManager dataImportManager) {
        this.dataImportManager = dataImportManager;
    }

    @Override
    protected List<String> getEssentialDataFiles() {
        return dataImportManager.getEssentialDataFiles();
    }

    @Override
    protected List<String> getSampleDataFiles() {
        return dataImportManager.getSampleDataFiles();
    }

    @Override
    protected String getEssentialDataDirectory() {
        return dataImportManager.getEssentialDataDirectory();
    }

    @Override
    protected String getSampleDataDirectory() {
        return dataImportManager.getSampleDataDirectory();
    }

    @Override
    protected ResponseEntity<Map<String, String>> executeLoad(boolean essential, boolean sample) {
        return executeAsyncLoad(dataImportManager, essential, sample);
    }
}
