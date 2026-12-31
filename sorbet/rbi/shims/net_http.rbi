# typed: strict

class Net::HTTP
  #: (Numeric? sec) -> void
  def write_timeout=(sec); end

  #: (bool ignore_eof) -> void
  def ignore_eof=(ignore_eof); end
end
