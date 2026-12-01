package mz.rise.core.platform.web;

import java.lang.reflect.InvocationTargetException;
import java.lang.reflect.Method;

import org.springframework.core.convert.converter.Converter;
import org.springframework.core.convert.converter.ConverterFactory;

/**
 * Binds query and path parameters to the contract's generated enums by their API value
 * ({@code merchant-portal}), not by the Java constant name ({@code MERCHANT_PORTAL}).
 */
@SuppressWarnings({"rawtypes", "unchecked"})
class ContractEnumConverter implements ConverterFactory<String, Enum> {

    private static final String CONTRACT_PACKAGE = "mz.rise.contract.model";

    @Override
    public <T extends Enum> Converter<String, T> getConverter(Class<T> type) {
        if (!type.getPackageName().equals(CONTRACT_PACKAGE)) {
            return value -> (T) Enum.valueOf(type, value.trim());
        }
        Method fromValue;
        try {
            fromValue = type.getMethod("fromValue", String.class);
        } catch (NoSuchMethodException e) {
            return value -> (T) Enum.valueOf(type, value.trim());
        }
        return value -> {
            try {
                return (T) fromValue.invoke(null, value.trim());
            } catch (InvocationTargetException e) {
                throw new IllegalArgumentException(e.getCause().getMessage(), e.getCause());
            } catch (IllegalAccessException e) {
                throw new IllegalStateException(e);
            }
        };
    }
}
