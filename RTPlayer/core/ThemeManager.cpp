#include "ThemeManager.h"

#include <QGuiApplication>
#include <QSettings>
#include <QStyleHints>

ThemeManager::ThemeManager(QObject *parent)
    : QObject(parent)
{
    loadSettings();
    updateEffectiveDark();

    if (auto *hints = QGuiApplication::styleHints()) {
        connect(hints, &QStyleHints::colorSchemeChanged, this, [this]() {
            if (m_themeMode == System) {
                updateEffectiveDark();
            }
        });
    }
}

void ThemeManager::setThemeMode(int mode)
{
    if (mode < System || mode > Dark || m_themeMode == mode) {
        return;
    }
    m_themeMode = mode;
    saveSettings();
    updateEffectiveDark();
    emit themeChanged();
}

void ThemeManager::setAccentColor(const QColor &color)
{
    if (!color.isValid() || m_accentColor == color) {
        return;
    }
    m_accentColor = color;
    saveSettings();
    emit themeChanged();
}

void ThemeManager::toggleLightDark()
{
    setThemeMode(m_isDark ? Light : Dark);
}

QColor ThemeManager::accentSoft() const
{
    QColor c = m_accentColor;
    c.setAlphaF(m_isDark ? 0.18 : 0.14);
    return c;
}

QColor ThemeManager::accentBorder() const
{
    QColor c = m_accentColor;
    c.setAlphaF(m_isDark ? 0.50 : 0.55);
    return c;
}

QColor ThemeManager::accentText() const
{
    // 浅色模式下略微压深主题色以保证高对比度可读性
    return m_isDark ? m_accentColor : m_accentColor.darker(135);
}

QColor ThemeManager::textOnAccent() const
{
    const double luma = 0.299 * m_accentColor.redF()
                      + 0.587 * m_accentColor.greenF()
                      + 0.114 * m_accentColor.blueF();
    return luma > 0.62 ? QColor("#111318") : QColor("#FFFFFF");
}

void ThemeManager::updateEffectiveDark()
{
    bool nextDark = false;
    if (m_themeMode == Dark) {
        nextDark = true;
    } else if (m_themeMode == Light) {
        nextDark = false;
    } else {
        if (const auto *hints = QGuiApplication::styleHints()) {
            nextDark = (hints->colorScheme() == Qt::ColorScheme::Dark);
        }
    }

    if (m_isDark != nextDark) {
        m_isDark = nextDark;
        emit themeChanged();
    }
}

void ThemeManager::loadSettings()
{
    QSettings settings;
    m_themeMode = settings.value("theme/mode", Light).toInt();
    if (m_themeMode < System || m_themeMode > Dark) {
        m_themeMode = Light;
    }
    const QString savedAccent = settings.value("theme/accentColor", "#38B6FF").toString();
    const QColor parsed(savedAccent);
    if (parsed.isValid()) {
        m_accentColor = parsed;
    }
}

void ThemeManager::saveSettings() const
{
    QSettings settings;
    settings.setValue("theme/mode", m_themeMode);
    settings.setValue("theme/accentColor", m_accentColor.name(QColor::HexRgb));
}
