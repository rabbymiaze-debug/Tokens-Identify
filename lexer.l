/* ============================================================
   lexer.l
   Module 2 & 3: FILE INPUT MODULE + LEXICAL ANALYZER
   HTML Syntax Analyzer - Compiler Design Project
   Built with Flex (LEX)
   ============================================================ */

%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "parser.tab.h"

int line_num = 1;             /* current line number (used for error messages) */
int lexical_error_count = 0;  /* total lexical errors found                    */

static void count_newlines(const char *text) {
    for (const char *p = text; *p; p++) {
        if (*p == '\n') line_num++;
    }
}
%}

%option noyywrap

 /* ---------- Exclusive start conditions ---------- */
%x TAG_STATE
%x COMMENT_STATE
%x DOCTYPE_STATE

%%

 /* ---------- Comments: <!-- ... --> (ignored, per Module 3) ---------- */
"<!--"                          { BEGIN(COMMENT_STATE); }
<COMMENT_STATE>"-->"            { BEGIN(INITIAL); }
<COMMENT_STATE>\n               { line_num++; }
<COMMENT_STATE>.                { /* ignore comment body */ }

 /* ---------- DOCTYPE declaration: <!DOCTYPE html> (ignored) ---------- */
"<!"[Dd][Oo][Cc][Tt][Yy][Pp][Ee] { BEGIN(DOCTYPE_STATE); }
<DOCTYPE_STATE>">"              { BEGIN(INITIAL); }
<DOCTYPE_STATE>\n               { line_num++; }
<DOCTYPE_STATE>.                { /* ignore */ }

 /* ---------- Enter a tag: "<" or "</" ---------- */
"</"                             { BEGIN(TAG_STATE); return LT_SLASH; }
"<"                              { BEGIN(TAG_STATE); return LT; }

 /* ---------- Inside a tag ---------- */
<TAG_STATE>{
    ">"                          { BEGIN(INITIAL); return GT; }
    "/>"                         { BEGIN(INITIAL); return SELF_CLOSE; }
    "="                          { return EQUAL; }

    \"[^\"]*\"                   {
                                     yylval.str = strdup(yytext);
                                     return STRING;
                                 }
    '[^']*'                      {
                                     yylval.str = strdup(yytext);
                                     return STRING;
                                 }

    [a-zA-Z][a-zA-Z0-9\-]*       {
                                     yylval.str = strdup(yytext);
                                     return TAG_NAME;
                                 }

    [ \t]+                       { /* ignore whitespace inside tag */ }
    \n                           { line_num++; }

    .                            {
                                     printf("Lexical Error at line %d: Invalid character '%s' inside tag\n",
                                            line_num, yytext);
                                     lexical_error_count++;
                                 }
}

 /* ---------- Plain text content between tags ---------- */
[^<]+                            {
                                     count_newlines(yytext);
                                     yylval.str = strdup(yytext);
                                     return TEXT;
                                 }

%%
