# frozen_string_literal: true

module ErrorHighlight
  module PrismCompat
    COMPATIBLE =
      if defined?(Ruby::Prism)
        Prism = Ruby::Prism

        # Ruby::Prism is the exact parser used to compile the ISEQs.
        true
      else
        require "prism"
        Prism = ::Prism

        # From Prism's docs/ast_version.md. CRuby backports can change node IDs
        # without changing Prism::VERSION.
        CRUBY_AST_VERSIONS = {
          "f45010833071b953744658842369e3496dfacb48" => 4, # 3.4.0
          "48d4efcb85000e1ebae42004e963b5d0cedddcf2" => 4, # 3.4.1
          "d2930f8e7a5db8a7337fa43370940381b420cc3e" => 6, # 3.4.2
          "d0b7e5b6a04bde21ca483d20a1546b28b401c2d4" => 8, # 3.4.3
          "a38531fd3f617bf734ef7d6c595325f69985ea1d" => 8, # 3.4.4
          "20cda200d3ce092571d0b5d342dadca69636cb0f" => 9, # 3.4.5
          "dbd83256b1cec76c69756ecb8758b9e1079833de" => 10, # 3.4.6
          "7a5688e2a27668e48f8d6ff4af5b2208b98a2f5e" => 10, # 3.4.7
          "995b59f66677d44767ce9faac6957e5543617ff9" => 11, # 3.4.8
          "76cca827ab52ab1d346a728f068d5b8da3e2952b" => 11, # 3.4.9
          "2b0b7728dc7f0561c35c3d8c4489945c94b783ad" => 14, # 3.4.10
          "592f1ffdb36153e8be83603ade3c2e9ab6138a77" => 14, # 3.4.11
          "366f5fdc00cbd2e7997e03b6654d10163ff19bad" => 14, # 3.4.12
          "48857d6f2eaab8fb6dc64d15fc6ff44bf2bd995a" => 14, # 3.4.13
          "553f1675f3a9cece340b90f374a4245dccac2272" => 12, # 4.0.0
          "e04267a14b1a5dea2d2c368e48d41bd3db441f4f" => 12, # 4.0.1
          "d3da9fec828481422cc4084892454bf572d7af5a" => 13, # 4.0.2
          "85ddef263a956b1a2dc77d6105f47a847a5bbd00" => 13, # 4.0.3
          "b89eb1bcbfcd0cca47e07d5d105a9df21a5b5feb" => 13, # 4.0.4
          "64336ffd0ee9e1f4c05891695a3d7b49cb709721" => 13, # 4.0.5
          "03b6d3f8898a28604fe6cb00eae3226b821168f4" => 13, # 4.0.6
          "229531a6cfbf07e3caef30dbac24a2a3f3fed482" => 13, # 4.0.7
          "60c3d71bfbf9790229c682e26f8ec968f078c7da" => 13, # 4.0.8
          "3e93b23afcec3433f6aecc34b5d832799d754238" => 13, # 4.0.9
          "a704b7cd95a42cc0cf5f307137bf3aac0285b915" => 13, # 4.0.10
        }.freeze
        private_constant :CRUBY_AST_VERSIONS

        PRISM_AST_VERSIONS = {
          "1.0.0" => 1,
          "1.1.0" => 2,
          "1.2.0" => 3,
          "1.3.0" => 4,
          "1.3.1" => 5,
          "1.3.2" => 5,
          "1.4.0" => 7,
          "1.5.0" => 10,
          "1.5.1" => 10,
          "1.5.2" => 11,
          "1.6.0" => 11,
          "1.7.0" => 12,
          "1.8.0" => 12,
          "1.8.1" => 13,
          "1.8.2" => 13,
          "1.9.0" => 12,
          "2.0.0.rc1" => 15,
          "2.0.0.rc2" => 16,
          "2.0.0" => 16,
          "2.1.0" => 16,
          "2.2.0" => 17,
        }.freeze
        private_constant :PRISM_AST_VERSIONS

        if RUBY_ENGINE == "ruby" && Prism::BACKEND == :CEXT
          # The native extension defines VERSION. A dynamically loaded extension
          # records its absolute path at line 0. For the built-in extension,
          # CRuby reports "prism/prism.so" or the Ruby line that required it.
          file, line = Prism.const_source_location(:VERSION)
          builtin = file == "prism/prism.so" || line&.positive?
        end

        if RUBY_ENGINE != "ruby"
          # Backtrace node IDs come from RubyVM::AbstractSyntaxTree on CRuby.
          false
        elsif builtin
          # The bundled parser gained node IDs in Prism 1.0.0.
          Prism::Node.method_defined?(:node_id)
        elsif (cruby_ast_version = CRUBY_AST_VERSIONS[RUBY_REVISION]).nil?
          # An unlisted VM revision may carry different Prism backports.
          false
        elsif defined?(Prism::AST_VERSION)
          cruby_ast_version == Prism::AST_VERSION
        else
          cruby_ast_version == PRISM_AST_VERSIONS[Prism::VERSION]
        end
      end

    private_constant :COMPATIBLE

    def self.compatible?
      COMPATIBLE
    end
  end
end
