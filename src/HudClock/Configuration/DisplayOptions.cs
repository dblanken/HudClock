namespace HudClock.Configuration;

/// <summary>Position of the main HUD panel on the screen.</summary>
internal enum HudAnchor
{
    TopLeft,
    TopCenter,
    TopRight,
    BottomLeft,
    BottomCenter,
    BottomRight,
}

/// <summary>Options affecting where the HUD is drawn.</summary>
internal sealed class DisplayOptions
{
    public const int DefaultPanelWidth = 300;
    public const int MinPanelWidth = 250;
    public const int MaxPanelWidth = 600;

    private int _panelWidth = DefaultPanelWidth;

    public HudAnchor Anchor { get; set; } = HudAnchor.TopLeft;

    /// <summary>
    /// Width in logical pixels of the main HUD's text area. The season icon and
    /// room indicator stay pinned to its right edge, so widening it gives the
    /// text more room before it reaches the icon. Clamped on assignment so a
    /// hand-edited settings file can't produce a degenerate layout.
    /// </summary>
    public int PanelWidth
    {
        get => _panelWidth;
        set => _panelWidth = Math.Clamp(value, MinPanelWidth, MaxPanelWidth);
    }
}
