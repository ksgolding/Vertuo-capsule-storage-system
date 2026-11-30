using System;
using System.Drawing;
using System.Drawing.Imaging;

// The Nature palette's background must not also be used as a model color.
public static class VertuoTransparentPng
{
    public static void Convert(string input, string output, int scale)
    {
        if (scale < 1) throw new ArgumentOutOfRangeException("scale");
        using (var source = new Bitmap(input))
        {
            if (source.Width % scale != 0 || source.Height % scale != 0)
                throw new ArgumentException("Render dimensions must be divisible by scale.");
            int background = Color.FromArgb(255, 250, 250, 250).ToArgb();
            if (source.GetPixel(0, 0).ToArgb() != background ||
                source.GetPixel(source.Width - 1, source.Height - 1).ToArgb() != background)
                throw new InvalidOperationException("Expected the Nature background and an uncropped model.");
            using (var target = new Bitmap(source.Width / scale, source.Height / scale, PixelFormat.Format32bppArgb))
            {
                int samples = scale * scale;
                for (int y = 0; y < target.Height; y++)
                for (int x = 0; x < target.Width; x++)
                {
                    int count = 0, red = 0, green = 0, blue = 0;
                    for (int dy = 0; dy < scale; dy++)
                    for (int dx = 0; dx < scale; dx++)
                    {
                        var pixel = source.GetPixel(x * scale + dx, y * scale + dy);
                        if (pixel.ToArgb() == background) continue;
                        count++;
                        red += pixel.R; green += pixel.G; blue += pixel.B;
                    }
                    // Average foreground colors only; background never bleeds into edges.
                    target.SetPixel(x, y, count == 0 ? Color.Transparent :
                        Color.FromArgb((255 * count + samples / 2) / samples,
                            (red + count / 2) / count, (green + count / 2) / count,
                            (blue + count / 2) / count));
                }
                target.Save(output, ImageFormat.Png);
            }
        }
    }
}
