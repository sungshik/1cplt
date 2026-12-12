module icplt::core::Main

import util::LanguageServer;

import icplt::core::\appl::IDE;

void main() {
    Language lang = language()[name = "1CPLT"][extensions = {"1cp"}];
    icplt::core::\appl::IDE::register(lang = lang);
}
