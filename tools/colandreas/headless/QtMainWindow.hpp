#pragma once

#include <cstdarg>
#include <cstdio>

class MainWindow
{
public:
    void addMessage(const char *message)
    {
        if (message)
            std::fputs(message, stdout);
        std::fputc('\n', stdout);
    }

    void addFormattedMessage(const char *format, ...)
    {
        if (!format)
            return;

        char buffer[4096];
        va_list args;
        va_start(args, format);
        std::vsnprintf(buffer, sizeof(buffer), format, args);
        va_end(args);
        std::puts(buffer);
    }

    void setProgress(int) {}
    void reportProgress(int, const char *message)
    {
        if (message)
            std::fputs(message, stdout);
    }
};

extern MainWindow *mainWindow;
