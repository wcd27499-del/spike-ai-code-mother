package com.spike.spikeaicodemother.core;

import com.spike.spikeaicodemother.exception.BusinessException;
import com.spike.spikeaicodemother.exception.ErrorCode;
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;

class AiCodeGeneratorFacadeValidationTest {

    @Test
    void nullGenerationTypeShouldFailBeforeCreatingAiService() {
        AiCodeGeneratorFacade facade = new AiCodeGeneratorFacade();

        BusinessException exception = assertThrows(BusinessException.class,
                () -> facade.generateAndSaveCode("测试", null, 1L));

        assertEquals(ErrorCode.PARAMS_ERROR.getCode(), exception.getCode());
    }
}
