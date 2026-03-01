class Xfoil < Formula
  desc "Subsonic airfoil development system (patched for macOS ARM64)"
  homepage "https://github.com/chrislupp/xfoil-applesilicon"
  url "https://github.com/chrislupp/xfoil-applesilicon/archive/refs/tags/v6.99.tar.gz"
  sha256 "da955d71f94fb64f41d8baad1679dd4cef8b5149670b84cec9b001d61417b75d"
  license "GPL-2.0-or-later"

  depends_on "gcc" => :build # for gfortran
  depends_on "libx11"

  def install
    # Point X11 includes/libs to Homebrew's libx11 instead of /opt/X11
    inreplace "plotlib/config.make" do |s|
      s.gsub! "-I/opt/X11/include", "-I#{Formula["libx11"].opt_include}"
      s.gsub! "-L/opt/X11/lib", "-L#{Formula["libx11"].opt_lib}"
    end

    inreplace "bin/Makefile" do |s|
      s.gsub! "-I/opt/X11/include", "-I#{Formula["libx11"].opt_include}"
      s.gsub! "-L/opt/X11/lib", "-L#{Formula["libx11"].opt_lib}"
    end

    # Hardcode the Homebrew install path as the default osmap.dat location.
    # The OSMAP env var still overrides this at runtime (via getosfile.c).
    # Use Fortran continuation to stay within the 72-column line limit.
    inreplace "osrc/osmap.f",
              "      DATA OSFILE / '../orrs/osmap.dat' /",
              "      DATA OSFILE /\n     &'#{pkgshare}/osmap.dat' /"

    # Build the plot library
    system "make", "-C", "plotlib"

    # Build binaries with full OS map support
    system "make", "-C", "bin",
           "xfoil", "pplot", "pxplot",
           "OSOBJ=frplot.o ntcalc.o osmap.o getosfile.o"

    bin.install "bin/xfoil", "bin/pplot", "bin/pxplot"
    pkgshare.install "orrs/osmap.dat"
  end

  def caveats
    <<~EOS
      An X11 server (e.g. XQuartz) is required at runtime for GUI and plotting.
      Install XQuartz from https://www.xquartz.org or via:
        brew install --cask xquartz
    EOS
  end

  test do
    output = pipe_output("#{bin}/xfoil", "QUIT\n", 0)
    assert_match "XFOIL", output
  end
end
