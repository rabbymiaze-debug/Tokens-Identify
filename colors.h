/* ============================================================
   colors.h
   Shared ANSI color codes for the HTML Syntax Analyzer's
   terminal output. Included by both parser.y and main.c.
   Supported by VS Code's integrated terminal, WSL/Ubuntu bash,
   and most modern terminals.
   ============================================================ */
#ifndef COLORS_H
#define COLORS_H

#define C_RESET   "\033[0m"
#define C_BOLD    "\033[1m"
#define C_HEAD    "\033[1;36m"   /* cyan   - section headers        */
#define C_TAG     "\033[1;33m"   /* yellow - tag names               */
#define C_OK      "\033[1;32m"   /* green  - matched tags / success  */
#define C_ERR     "\033[1;31m"   /* red    - errors                  */
#define C_ATTR    "\033[0;36m"   /* cyan   - attribute details       */
#define C_DIM     "\033[2m"      /* dim    - secondary hints         */

#endif
