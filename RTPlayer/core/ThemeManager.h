#pragma once

#include <QColor>
#include <QObject>
#include <QString>
#include <QQmlEngine>

class ThemeManager : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON

    // 用户配置项：0 = System(跟随系统), 1 = Light(浅色), 2 = Dark(深色)
    Q_PROPERTY(int themeMode READ themeMode WRITE setThemeMode NOTIFY themeChanged)
    Q_PROPERTY(bool isDark READ isDark NOTIFY themeChanged)
    Q_PROPERTY(QColor accentColor READ accentColor WRITE setAccentColor NOTIFY themeChanged)

    // 语义化表面与文字 Token（Home + PlayerPage Light/Dark 精确对齐 Figma）
    Q_PROPERTY(QColor bgWindow READ bgWindow NOTIFY themeChanged)
    Q_PROPERTY(QColor bgChrome READ bgChrome NOTIFY themeChanged)
    Q_PROPERTY(QColor bgContent READ bgContent NOTIFY themeChanged)
    Q_PROPERTY(QColor bgSurface READ bgSurface NOTIFY themeChanged)
    Q_PROPERTY(QColor bgCard READ bgCard NOTIFY themeChanged)
    Q_PROPERTY(QColor bgInput READ bgInput NOTIFY themeChanged)
    Q_PROPERTY(QColor bgHover READ bgHover NOTIFY themeChanged)
    Q_PROPERTY(QColor bgTagChip READ bgTagChip NOTIFY themeChanged)

    Q_PROPERTY(QColor textPrimary READ textPrimary NOTIFY themeChanged)
    Q_PROPERTY(QColor textSecondary READ textSecondary NOTIFY themeChanged)
    Q_PROPERTY(QColor textMuted READ textMuted NOTIFY themeChanged)
    Q_PROPERTY(QColor iconPrimary READ iconPrimary NOTIFY themeChanged)
    Q_PROPERTY(QColor iconSecondary READ iconSecondary NOTIFY themeChanged)

    Q_PROPERTY(QColor borderSubtle READ borderSubtle NOTIFY themeChanged)
    Q_PROPERTY(QColor divider READ divider NOTIFY themeChanged)

    // 动态派生的强调色 Token（随 accentColor 自动推导）
    Q_PROPERTY(QColor accentHover READ accentHover NOTIFY themeChanged)
    Q_PROPERTY(QColor accentPressed READ accentPressed NOTIFY themeChanged)
    Q_PROPERTY(QColor accentSoft READ accentSoft NOTIFY themeChanged)
    Q_PROPERTY(QColor accentBorder READ accentBorder NOTIFY themeChanged)
    Q_PROPERTY(QColor accentText READ accentText NOTIFY themeChanged)
    Q_PROPERTY(QColor textOnAccent READ textOnAccent NOTIFY themeChanged)

    // 播放器画布始终保持深色影院底色
    Q_PROPERTY(QColor bgCinema READ bgCinema CONSTANT)

public:
    enum ThemeMode {
        System = 0,
        Light = 1,
        Dark = 2
    };
    Q_ENUM(ThemeMode)

    explicit ThemeManager(QObject *parent = nullptr);

    int themeMode() const { return m_themeMode; }
    void setThemeMode(int mode);

    bool isDark() const { return m_isDark; }

    QColor accentColor() const { return m_accentColor; }
    void setAccentColor(const QColor &color);

    Q_INVOKABLE void toggleLightDark();

    // Semantic tokens
    QColor bgWindow() const { return m_isDark ? QColor("#121419") : QColor("#FFFFFF"); }
    QColor bgChrome() const { return m_isDark ? QColor("#16181D") : QColor("#FFFFFF"); }
    QColor bgContent() const { return m_isDark ? QColor("#101216") : QColor("#F5F7FA"); }
    QColor bgSurface() const { return m_isDark ? QColor("#16181D") : QColor("#FFFFFF"); }
    QColor bgCard() const { return m_isDark ? QColor("#20232B") : QColor("#F5F7FA"); }
    QColor bgInput() const { return m_isDark ? QColor("#20232B") : QColor("#E2E6EC"); }
    QColor bgHover() const { return m_isDark ? QColor("#252934") : QColor("#EEF2F7"); }
    QColor bgTagChip() const { return m_isDark ? QColor(255, 255, 255, 18) : QColor("#F2F4F7"); }

    QColor textPrimary() const { return m_isDark ? QColor("#F3F4F6") : QColor("#1F2329"); }
    QColor textSecondary() const { return m_isDark ? QColor("#9BA3B4") : QColor("#5A606B"); }
    QColor textMuted() const { return m_isDark ? QColor("#6E7687") : QColor("#86909C"); }
    QColor iconPrimary() const { return m_isDark ? QColor("#E5E7EB") : QColor("#1F2329"); }
    QColor iconSecondary() const { return m_isDark ? QColor("#9CA3AF") : QColor("#5A606B"); }

    QColor borderSubtle() const { return m_isDark ? QColor(255, 255, 255, 18) : QColor("#E5E9F0"); }
    QColor divider() const { return m_isDark ? QColor(255, 255, 255, 16) : QColor("#EEF0F4"); }

    QColor accentHover() const { return m_accentColor.lighter(110); }
    QColor accentPressed() const { return m_accentColor.darker(115); }
    QColor accentSoft() const;
    QColor accentBorder() const;
    QColor accentText() const;
    QColor textOnAccent() const;

    QColor bgCinema() const { return QColor("#0B0C0F"); }

signals:
    void themeChanged();

private:
    void updateEffectiveDark();
    void loadSettings();
    void saveSettings() const;

    int m_themeMode = Light;
    bool m_isDark = false;
    QColor m_accentColor = QColor("#38B6FF");
};
