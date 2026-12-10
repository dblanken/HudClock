using HudClock.Configuration;
using Xunit;

namespace HudClock.Tests.Configuration;

public class DisplayOptionsTests
{
    [Fact]
    public void PanelWidth_defaults_to_the_original_300()
        => Assert.Equal(300, new DisplayOptions().PanelWidth);

    [Theory]
    [InlineData(0, 250)]
    [InlineData(450, 450)]
    [InlineData(5000, 600)]
    public void PanelWidth_is_clamped(int value, int expected)
        => Assert.Equal(expected, new DisplayOptions { PanelWidth = value }.PanelWidth);
}
