/* ============================================================
   main.c
   Module 1 & 7: HTML INPUT FILE (driver) + OUTPUT MODULE
   HTML Syntax Analyzer - Compiler Design Project
   ============================================================ */

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "colors.h"

extern FILE *yyin;
extern int yyparse(void);
extern int line_num;
extern int syntax_error_count;
extern int lexical_error_count;

extern int opening_tag_count;
extern int closing_tag_count;
extern int self_close_count;
extern int attribute_count;
extern int show_attributes;   /* defined in parser.y, set here from CLI flags */

static void print_usage(const char *prog) {
    printf("Usage: %s <html_file> [options]\n", prog);
    printf("Options:\n");
    printf("  -a, --attributes   Show each attribute (name/value) as it is parsed\n");
    printf("  -h, --help         Show this help message\n");
    printf("\nExamples:\n");
    printf("  %s input.html\n", prog);
    printf("  %s input.html -a\n", prog);
}

int main(int argc, char *argv[]) {

    const char *filename = NULL;

    for (int i = 1; i < argc; i++) {
        if (strcmp(argv[i], "-a") == 0 || strcmp(argv[i], "--attributes") == 0) {
            show_attributes = 1;
        } else if (strcmp(argv[i], "-h") == 0 || strcmp(argv[i], "--help") == 0) {
            print_usage(argv[0]);
            return 0;
        } else {
            filename = argv[i];
        }
    }

    if (!filename) {
        print_usage(argv[0]);
        return 1;
    }

    yyin = fopen(filename, "r");
    if (!yyin) {
        perror("Error opening HTML file");
        return 1;
    }

    printf(C_HEAD "============================================================\n");
    printf("               HTML SYNTAX ANALYZER (C/Flex/Bison)\n");
    printf("============================================================\n" C_RESET);
    printf("Analyzing file : %s\n", filename);
    if (show_attributes) {
        printf(C_DIM "(attribute details enabled: -a)\n" C_RESET);
    }
    printf("------------------------------------------------------------\n");

    int parse_result = yyparse();

    fclose(yyin);

    int total_errors = syntax_error_count + lexical_error_count;

    printf("\n" C_HEAD "============================================================\n");
    printf("                     ANALYSIS REPORT\n");
    printf("============================================================\n" C_RESET);
    printf("Lexical Analysis    : %s (%d error%s)\n",
           lexical_error_count == 0 ? "Successful" : "Failed",
           lexical_error_count, lexical_error_count == 1 ? "" : "s");
    printf("Syntax Analysis     : %s (%d error%s)\n",
           (parse_result == 0 && syntax_error_count == 0) ? "Successful" : "Failed",
           syntax_error_count, syntax_error_count == 1 ? "" : "s");
    printf("Total Lines Scanned : %d\n", line_num);

    if (total_errors == 0 && parse_result == 0) {
        printf(C_OK "Result              : HTML Syntax is CORRECT\n" C_RESET);
    } else {
        printf(C_ERR "Result              : HTML Syntax contains ERRORS\n" C_RESET);
        printf("Please correct the error(s) above and try again.\n");
    }
    printf(C_HEAD "============================================================\n\n" C_RESET);

    printf(C_HEAD "============================================================\n");
    printf("                EXTRA HTML INFORMATION\n");
    printf("============================================================\n" C_RESET);
    printf("Opening Tags      : %d\n", opening_tag_count);
    printf("Closing Tags      : %d\n", closing_tag_count);
    printf("Self Closing Tags : %d\n", self_close_count);
    printf("Attributes        : %d\n", attribute_count);
    if (!show_attributes && attribute_count > 0) {
        printf(C_DIM "(run with -a or --attributes to see each attribute's name & value)\n" C_RESET);
    }
    printf(C_HEAD "============================================================\n" C_RESET);

    return (total_errors == 0 && parse_result == 0) ? 0 : 1;
}
