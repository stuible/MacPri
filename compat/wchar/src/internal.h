#pragma once

#include <algorithm>
#include <cstddef>
#include <cstdarg>
#include <cstdio>
#include <cwchar>
#include <string_view>

namespace wchar_compat
{

inline std::u16string_view View(const char16_t* const value)
{
    if (value == nullptr)
    {
        return {};
    }
    std::size_t length = 0;
    while (value[length] != u'\0')
    {
        ++length;
    }
    return {value, length};
}

inline int CopyResult(char16_t* const buffer, const std::size_t size, const std::u16string_view value)
{
    if (buffer == nullptr || size == 0)
    {
        return -1;
    }
    const std::size_t copied = std::min(value.size(), size - 1);
    std::copy_n(value.data(), copied, buffer);
    buffer[copied] = u'\0';
    return copied == value.size() ? static_cast<int>(copied) : -1;
}

int WriteWide(std::FILE* stream, std::u16string_view value);

} // namespace wchar_compat

// -fshort-wchar code passes UTF-16 to these C library names. Each asm label defines the C symbol
// itself inside the executable, so every call in the image binds here, while system libraries keep
// their own 4-byte wchar_t versions.
extern "C"
{
int utf16_fclose(std::FILE* stream) __asm__("_fclose");
wint_t utf16_fgetwc(std::FILE* stream) __asm__("_fgetwc");
int utf16_fwprintf(std::FILE* stream, const char16_t* format, ...) __asm__("_fwprintf");
int utf16_wprintf(const char16_t* format, ...) __asm__("_wprintf");
int utf16_vswprintf(char16_t* buffer, std::size_t size, const char16_t* format, va_list arguments) __asm__("_vswprintf");
std::size_t utf16_wcslen(const char16_t* value) __asm__("_wcslen");
std::size_t utf16_wcsnlen(const char16_t* value, std::size_t maximum) __asm__("_wcsnlen");
int utf16_wcscmp(const char16_t* left, const char16_t* right) __asm__("_wcscmp");
int utf16_wcsncmp(const char16_t* left, const char16_t* right, std::size_t count) __asm__("_wcsncmp");
int utf16_wcscasecmp(const char16_t* left, const char16_t* right) __asm__("_wcscasecmp");
char16_t* utf16_wcschr(const char16_t* value, char16_t character) __asm__("_wcschr");
char16_t* utf16_wcsrchr(const char16_t* value, char16_t character) __asm__("_wcsrchr");
char16_t* utf16_wcsstr(const char16_t* value, const char16_t* searched) __asm__("_wcsstr");
std::size_t utf16_wcscspn(const char16_t* value, const char16_t* rejected) __asm__("_wcscspn");
char16_t* utf16_wmemchr(const char16_t* value, char16_t character, std::size_t count) __asm__("_wmemchr");
int utf16_wmemcmp(const char16_t* left, const char16_t* right, std::size_t count) __asm__("_wmemcmp");
char16_t* utf16_wmemcpy(char16_t* destination, const char16_t* source, std::size_t count) __asm__("_wmemcpy");
char16_t* utf16_wmemmove(char16_t* destination, const char16_t* source, std::size_t count) __asm__("_wmemmove");
char16_t* utf16_wmemset(char16_t* destination, char16_t value, std::size_t count) __asm__("_wmemset");
}
