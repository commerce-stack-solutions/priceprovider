package io.commercestacksolutions.priceproviderservice.web.controller;

import io.commercestacksolutions.commons.web.controller.BaseExceptionHandlerAdvice;
import org.springframework.web.bind.annotation.ControllerAdvice;

/**
 * Global REST exception handler for Price Provider Service, inheriting standard
 * platform exception mappings from {@link BaseExceptionHandlerAdvice}.
 */
@ControllerAdvice
public class ExceptionHandlerAdvice extends BaseExceptionHandlerAdvice {
}