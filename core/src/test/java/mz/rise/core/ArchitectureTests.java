package mz.rise.core;

import static com.tngtech.archunit.lang.syntax.ArchRuleDefinition.fields;
import static com.tngtech.archunit.lang.syntax.ArchRuleDefinition.noClasses;

import com.tngtech.archunit.core.importer.ImportOption;
import com.tngtech.archunit.junit.AnalyzeClasses;
import com.tngtech.archunit.junit.ArchTest;
import com.tngtech.archunit.lang.ArchRule;

import org.springframework.beans.factory.annotation.Autowired;

/** Coding rules from CLAUDE.md, checked on every build. */
@AnalyzeClasses(packages = "mz.rise.core", importOptions = ImportOption.DoNotIncludeTests.class)
class ArchitectureTests {

    @ArchTest
    static final ArchRule noFieldInjection =
            fields().should().notBeAnnotatedWith(Autowired.class)
                    .because("dependencies are passed through constructors")
                    .allowEmptyShould(true);

    @ArchTest
    static final ArchRule noLegacyDates =
            noClasses().should().dependOnClassesThat().haveFullyQualifiedName("java.util.Date")
                    .because("times use java.time types (UTC in the API)");

    @ArchTest
    static final ArchRule noFloatingPointMoney =
            fields().that().haveNameMatching(".*(?i)(cents|amount|price|total|fee).*")
                    .should().notHaveRawType(double.class)
                    .andShould().notHaveRawType(Double.class)
                    .andShould().notHaveRawType(float.class)
                    .because("money is long centavos, never floating point")
                    .allowEmptyShould(true);
}
