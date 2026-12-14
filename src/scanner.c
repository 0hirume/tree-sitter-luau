#include "tree_sitter/parser.h"

#include <stdbool.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>

enum TokenType {
    BLOCK_COMMENT_START,
    BLOCK_COMMENT_CONTENT,
    BLOCK_COMMENT_END,
    LINE_COMMENT_START,
    LINE_COMMENT_CONTINUATION,
    LINE_COMMENT_PREFIX,
    LINE_COMMENT_END,
    LINE_COMMENT_CONTENT,
    LONG_STRING,
    INTERPOLATION_OPEN,
    DECIMAL_ESCAPE,
    CALL_PARENTHESIS,
    TYPE_CLOSE,
    AMBIGUOUS_PARENTHESIS,
    ATTRIBUTE_NAME,
};

static const char *const ATTRIBUTE_NAMES[] = {"checked", "deprecated", "native", "noinline"};

typedef struct {
    uint32_t delimiter_depth;
    bool standalone;
} Scanner;

static void advance(TSLexer *lexer) {
    lexer->advance(lexer, false);
}

static void skip(TSLexer *lexer) {
    lexer->advance(lexer, true);
}

static bool consume(TSLexer *lexer, int32_t character) {
    if (lexer->lookahead != character) {
        return false;
    }

    advance(lexer);

    return true;
}

static bool is_newline(int32_t character) {
    return character == '\r' || character == '\n';
}

static bool is_space(int32_t character) {
    return character == ' ' || character == '\t' || character == '\v' || character == '\f' || is_newline(character);
}

static bool consume_opening_bracket(TSLexer *lexer, uint32_t *delimiter_depth) {
    if (!consume(lexer, '[')) {
        return false;
    }

    *delimiter_depth = 0;

    while (consume(lexer, '=')) {
        (*delimiter_depth)++;
    }

    return consume(lexer, '[');
}

static bool consume_closing_bracket(TSLexer *lexer, uint32_t delimiter_depth) {
    if (!consume(lexer, ']')) {
        return false;
    }

    uint32_t closing_depth = 0;

    while (consume(lexer, '=')) {
        closing_depth++;
    }

    return closing_depth == delimiter_depth && consume(lexer, ']');
}

static bool is_identifier_character(int32_t character, bool first) {
    return (character >= 'a' && character <= 'z') || (character >= 'A' && character <= 'Z') || character == '_' ||
           (!first && character >= '0' && character <= '9');
}

static bool scan_attribute_name(TSLexer *lexer) {
    char name[16];
    size_t length = 0;

    if (!is_identifier_character(lexer->lookahead, true)) {
        return false;
    }

    while (is_identifier_character(lexer->lookahead, false)) {
        if (length == sizeof name - 1) {
            return false;
        }

        name[length++] = (char)lexer->lookahead;
        advance(lexer);
    }

    name[length] = '\0';

    for (size_t index = 0; index < sizeof ATTRIBUTE_NAMES / sizeof ATTRIBUTE_NAMES[0]; index++) {
        if (strcmp(name, ATTRIBUTE_NAMES[index]) == 0) {
            lexer->mark_end(lexer);
            lexer->result_symbol = ATTRIBUTE_NAME;

            return true;
        }
    }

    return false;
}

static bool scan_long_bracket(TSLexer *lexer) {
    uint32_t delimiter_depth;

    if (!consume_opening_bracket(lexer, &delimiter_depth)) {
        return false;
    }

    while (!lexer->eof(lexer)) {
        if (lexer->lookahead != ']') {
            advance(lexer);
            continue;
        }

        if (consume_closing_bracket(lexer, delimiter_depth)) {
            lexer->mark_end(lexer);

            return true;
        }
    }

    return false;
}

static bool scan_comment_start(Scanner *scanner, TSLexer *lexer, bool standalone) {
    if (!consume(lexer, '-') || !consume(lexer, '-')) {
        return false;
    }

    scanner->standalone = standalone && lexer->lookahead != '!';

    lexer->mark_end(lexer);

    if (lexer->lookahead == '[') {
        uint32_t delimiter_depth;

        if (consume_opening_bracket(lexer, &delimiter_depth)) {
            scanner->delimiter_depth = delimiter_depth;
            lexer->mark_end(lexer);
            lexer->result_symbol = BLOCK_COMMENT_START;

            return true;
        }
    } else {
        consume(lexer, '-');
        consume(lexer, ' ');
        lexer->mark_end(lexer);
    }

    lexer->result_symbol = LINE_COMMENT_START;

    return true;
}

static bool scan_block_comment(Scanner *scanner, TSLexer *lexer, const bool *valid_symbols) {
    bool content = false;

    while (!lexer->eof(lexer)) {
        if (lexer->lookahead != ']') {
            advance(lexer);
            content = true;
            continue;
        }

        lexer->mark_end(lexer);

        if (consume_closing_bracket(lexer, scanner->delimiter_depth)) {
            if (content) {
                lexer->result_symbol = BLOCK_COMMENT_CONTENT;
            } else {
                lexer->mark_end(lexer);
                lexer->result_symbol = BLOCK_COMMENT_END;
            }

            return valid_symbols[lexer->result_symbol];
        }

        content = true;
    }

    return false;
}

void *tree_sitter_luau_external_scanner_create(void) {
    return calloc(1, sizeof(Scanner));
}

void tree_sitter_luau_external_scanner_destroy(void *payload) {
    free(payload);
}

unsigned tree_sitter_luau_external_scanner_serialize(void *payload, char *buffer) {
    Scanner *scanner = payload;

    for (unsigned index = 0; index < sizeof(scanner->delimiter_depth); index++) {
        buffer[index] = (char)(scanner->delimiter_depth >> (index * 8));
    }

    buffer[sizeof(scanner->delimiter_depth)] = scanner->standalone;

    return sizeof(scanner->delimiter_depth) + 1;
}

void tree_sitter_luau_external_scanner_deserialize(void *payload, const char *buffer, unsigned length) {
    Scanner *scanner = payload;

    scanner->delimiter_depth = 0;
    scanner->standalone = false;

    if (length == sizeof(scanner->delimiter_depth) + 1) {
        for (unsigned index = 0; index < sizeof(scanner->delimiter_depth); index++) {
            scanner->delimiter_depth |= (uint32_t)(uint8_t)buffer[index] << (index * 8);
        }

        scanner->standalone = buffer[sizeof(scanner->delimiter_depth)] != 0;
    }
}

bool tree_sitter_luau_external_scanner_scan(void *payload, TSLexer *lexer, const bool *valid_symbols) {
    Scanner *scanner = payload;

    if (valid_symbols[LINE_COMMENT_END] && valid_symbols[DECIMAL_ESCAPE]) {
        return false;
    }

    if (valid_symbols[BLOCK_COMMENT_CONTENT] || valid_symbols[BLOCK_COMMENT_END]) {
        return scan_block_comment(scanner, lexer, valid_symbols);
    }

    if (valid_symbols[LINE_COMMENT_CONTENT] && !is_newline(lexer->lookahead) && !lexer->eof(lexer)) {
        do {
            advance(lexer);
        } while (!is_newline(lexer->lookahead) && !lexer->eof(lexer));

        lexer->mark_end(lexer);
        lexer->result_symbol = LINE_COMMENT_CONTENT;

        return true;
    }

    if (valid_symbols[LINE_COMMENT_CONTINUATION] || valid_symbols[LINE_COMMENT_END]) {
        lexer->mark_end(lexer);
        lexer->result_symbol = LINE_COMMENT_END;

        if (!scanner->standalone || !is_newline(lexer->lookahead)) {
            return true;
        }

        while (is_space(lexer->lookahead)) {
            bool newline = is_newline(lexer->lookahead);
            advance(lexer);

            if (newline) {
                lexer->mark_end(lexer);
            }
        }

        if (!consume(lexer, '-') || !consume(lexer, '-') || lexer->lookahead == '!') {
            return true;
        }

        uint32_t delimiter_depth;

        if (consume_opening_bracket(lexer, &delimiter_depth)) {
            return true;
        }

        lexer->result_symbol = LINE_COMMENT_CONTINUATION;

        return true;
    }

    if (valid_symbols[DECIMAL_ESCAPE] && lexer->lookahead == '\\') {
        advance(lexer);

        if (lexer->lookahead < '0' || lexer->lookahead > '9') {
            return false;
        }

        unsigned value = 0;
        unsigned digits = 0;

        do {
            value = value * 10 + (unsigned)(lexer->lookahead - '0');
            digits++;
            advance(lexer);
        } while (digits < 3 && lexer->lookahead >= '0' && lexer->lookahead <= '9');

        if (value > 255) {
            return false;
        }

        lexer->mark_end(lexer);
        lexer->result_symbol = DECIMAL_ESCAPE;

        return true;
    }

    if (valid_symbols[INTERPOLATION_OPEN] && lexer->lookahead == '{') {
        advance(lexer);

        if (lexer->lookahead == '{') {
            return false;
        }

        lexer->mark_end(lexer);

        lexer->result_symbol = INTERPOLATION_OPEN;

        return true;
    }

    if (valid_symbols[INTERPOLATION_OPEN] || valid_symbols[DECIMAL_ESCAPE]) {
        return false;
    }

    if (valid_symbols[ATTRIBUTE_NAME]) {
        return scan_attribute_name(lexer);
    }

    bool continuation = valid_symbols[LINE_COMMENT_PREFIX];
    bool standalone = continuation || lexer->get_column(lexer) == 0;
    bool newline = false;

    while (lexer->lookahead == ' ' || lexer->lookahead == '\t' || lexer->lookahead == '\v' ||
           lexer->lookahead == '\f' || lexer->lookahead == '\r' || lexer->lookahead == '\n') {
        if (lexer->lookahead == '\r' || lexer->lookahead == '\n') {
            standalone = true;
            newline = true;
        }

        if (continuation) {
            advance(lexer);
        } else {
            skip(lexer);
        }
    }

    if (lexer->lookahead == '-' && (valid_symbols[LINE_COMMENT_START] || continuation)) {
        if (!scan_comment_start(scanner, lexer, standalone)) {
            return false;
        }

        if (continuation) {
            lexer->result_symbol = LINE_COMMENT_PREFIX;
        }

        return true;
    }

    // Luau rejects a call whose argument list starts on a later line as ambiguous, so no grammar rule accepts the
    // token produced for that case.
    if (!continuation && lexer->lookahead == '(' && valid_symbols[CALL_PARENTHESIS]) {
        advance(lexer);
        lexer->mark_end(lexer);
        lexer->result_symbol = newline ? AMBIGUOUS_PARENTHESIS : CALL_PARENTHESIS;

        return true;
    }

    // Luau lexes `>=` as one token, so a type list cannot close directly before `=`.
    if (!continuation && lexer->lookahead == '>' && valid_symbols[TYPE_CLOSE]) {
        advance(lexer);

        if (lexer->lookahead == '=') {
            return false;
        }

        lexer->mark_end(lexer);
        lexer->result_symbol = TYPE_CLOSE;

        return true;
    }

    if (lexer->lookahead == '[' && valid_symbols[LONG_STRING]) {
        if (scan_long_bracket(lexer)) {
            lexer->result_symbol = LONG_STRING;

            return true;
        }

        return false;
    }

    return false;
}
