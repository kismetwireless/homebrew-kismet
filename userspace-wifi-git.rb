# Userspace USB Wi-Fi git Formula
#
# Install with `brew install --HEAD userspace-wifi-git`, or add `--with-sdr` for usbsdr,
# the SoapySDR module and the GNU Radio block

class UserspaceWifiGit < Formula
  desc "Linux USB Wi-Fi drivers running in userspace on libusb"
  homepage "https://github.com/kismetwireless/userspace-wifi"
  license "GPL-2.0-or-later"
  head "https://github.com/kismetwireless/userspace-wifi.git", branch: "main"

  option "with-sdr", "Build usbsdr, the SoapySDR module and the GNU Radio block"

  depends_on "pkg-config" => :build
  depends_on "libusb"
  depends_on "xz"
  depends_on "zstd"

  if build.with? "sdr"
    depends_on "llvm" => :build
    depends_on "soapysdr"
  end

  def install
    args = ["PREFIX=#{prefix}"]

    if build.with? "sdr"
      soapy_abi = Formula["soapysdr"].version.major_minor
      args << "SDR=1"
      args << "OBJCOPY=#{formula_opt_bin("llvm")}/llvm-objcopy"
      args << "SOAPY_MODDIR=#{lib}/SoapySDR/modules#{soapy_abi}"
      args << "GRC_BLOCKSDIR=#{share}/gnuradio/grc/blocks"
    end

    system "make", *args
    system "make", "install", *args
  end

  def caveats
    <<~EOS
      List supported adapters and show what one can do with:

        uwifi list
        uwifi info

      Some adapters, such as Realtek's RTL8811CU, RTL8812BU and RTL8912AU, first show
      up as a Windows driver install CD.  Switch them to Wi-Fi once after plugging in
      with:

        sudo uwifi eject

      6GHz channels need a regulatory country, for example `uwifi -C US info`.
    EOS
  end

  test do
    assert_match "Usage", shell_output("#{bin}/uwifi 2>&1", 1)
  end
end
