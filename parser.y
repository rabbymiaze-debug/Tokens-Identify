/* ============================================================
   parser.y
   Module 4 & 5: SYNTAX ANALYZER + HTML GRAMMAR RULES
   HTML Syntax Analyzer - Compiler Design Project
   Built with Bison (YACC)
   ============================================================ */

%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "colors.h"

int yylex(void);
void yyerror(const char *s);

extern int line_num;          /* current line number, maintained by the lexer */
int syntax_error_count = 0;   /* total syntax errors found                    */

/* ---- counts shown in the "EXTRA HTML INFORMATION" summary ---- */
int opening_tag_count = 0;
int closing_tag_count = 0;
int self_close_count  = 0;
int attribute_count   = 0;

/* ---- set from main.c by the -a / --attributes flag ---- */
int show_attributes = 0;

/* Attributes are collected here while a tag's attribute_list is being
   parsed, then printed together right under that tag's "Tag / Type"
   header (in the tag's own final action) so the output stays readable
   and in the right order — no mid-rule actions needed. */
static char attr_buffer[2048] = "";

static void buffer_attribute(const char *line) {
    size_t used = strlen(attr_buffer);
    size_t room = sizeof(attr_buffer) - used - 1;
    if (room > 0) strncat(attr_buffer, line, room);
}
%}

/* ---------- Semantic value type ---------- */
%union {
    char *str;
}

/* ---------- Tokens (see TOKEN CATEGORIES table) ---------- */
%token <str> TAG_NAME STRING TEXT COMMENT
%token LT LT_SLASH GT EQUAL SELF_CLOSE

/* ---------- Non-terminal types ---------- */
%type <str> start_tag end_tag

%start document

%%

/* document -> html   (here: document -> element_list, generalized so any
   valid HTML fragment / full page can be analyzed) */
document:
      element_list
        {
            printf("\n" C_OK "[Parser] Document structure parsed.\n" C_RESET);
        }
    ;

/* elements -> element elements | epsilon */
element_list:
      element_list element
    | /* epsilon */
    ;

/* element -> heading | paragraph | image | anchor | list | div | text */
element:
      start_tag element_list end_tag
        {
            if (strcmp($1, $3) == 0) {
                printf(C_OK "Matched   : %s\n" C_RESET, $1);
            } else {
                printf(C_ERR "Syntax Error at line %d: Mismatched tag - expected </%s> but found </%s>\n" C_RESET,
                       line_num, $1, $3);
                syntax_error_count++;
            }
            free($1);
            free($3);
        }
    | self_closing_tag
    | TEXT
        {
            free($1);
        }
    | COMMENT
        {
            free($1);
        }
    ;

/* opening tag: < TAG_NAME attributes > */
start_tag:
      LT TAG_NAME attribute_list GT
        {
            printf("\n" C_TAG "Tag       : %s\n" C_RESET "Type      : Opening Tag\n", $2);
            if (show_attributes && attr_buffer[0] != '\0') {
                printf(C_ATTR "%s" C_RESET, attr_buffer);
            }
            attr_buffer[0] = '\0';
            opening_tag_count++;
            $$ = $2;   /* pass tag name up so it can be matched against end_tag */
        }
    ;

/* closing tag: </ TAG_NAME > */
end_tag:
      LT_SLASH TAG_NAME GT
        {
            closing_tag_count++;
            $$ = $2;
        }
    ;

/* self-closing tag: < TAG_NAME attributes / > */
self_closing_tag:
      LT TAG_NAME attribute_list SELF_CLOSE
        {
            printf("\n" C_TAG "Tag       : %s\n" C_RESET "Type      : Self-Closing Tag\n", $2);
            if (show_attributes && attr_buffer[0] != '\0') {
                printf(C_ATTR "%s" C_RESET, attr_buffer);
            }
            attr_buffer[0] = '\0';
            self_close_count++;
            free($2);
        }
    ;

/* attribute list: zero or more attributes, e.g. id="main" class='box' disabled */
attribute_list:
      attribute_list attribute
    | /* epsilon */
    ;

attribute:
      TAG_NAME EQUAL STRING
        {
            /* here TAG_NAME is being reused as a generic identifier token
               to represent the attribute name, e.g. id="main" */
            attribute_count++;
            if (show_attributes) {
                char line[320];
                snprintf(line, sizeof(line), "  Attribute : %s = %s\n", $1, $3);
                buffer_attribute(line);
            }
            free($1);
            free($3);
        }
    | TAG_NAME
        {
            attribute_count++;
            if (show_attributes) {
                char line[320];
                snprintf(line, sizeof(line), "  Attribute : %s\n", $1);
                buffer_attribute(line);
            }
            free($1);
        }
    ;

%%

void yyerror(const char *s) {
    printf(C_ERR "Syntax Error at line %d: %s\n" C_RESET, line_num, s);
    syntax_error_count++;
}
