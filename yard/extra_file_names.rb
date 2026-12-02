# frozen_string_literal: true

# Names YARD extra-file pages after their path under `docs/`, not their basename.
#
# YARD writes each extra file to `file.<basename>.html`, so two generated pages
# with the same file name in different folders (the `folder` query and the
# `Folder` object) would overwrite each other. With this patch,
# `docs/graphql/types/objects/folder.md` becomes
# `file.graphql-types-objects-folder.html`.
#
# Loaded from `.yardopts` (`--load`). Keep in sync with `yardPage()` in
# `scripts/formatter.mjs`.
# `yard doc` reads `.yardopts` more than once, so load the patch only once.
return if defined?(ExtraFileNames)

module ExtraFileNames
  DOCS_DIR = %r{\A(?:\./)?docs/}.freeze

  def initialize(filename, contents = nil)
    super
    return unless filename.to_s.match?(DOCS_DIR)

    self.name = filename.to_s.sub(DOCS_DIR, '').sub(/\.[^.\/]+\z/, '').tr('/', '-')
  end
end

YARD::CodeObjects::ExtraFileObject.prepend(ExtraFileNames)
