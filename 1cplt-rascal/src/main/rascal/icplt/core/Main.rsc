module icplt::core::Main

import icplt::core::\appl::IDE;
import util::LanguageServer;

void main() {
    Language lang = language()[name = "1CPLT"][extensions = {"1cp"}];
    icplt::core::\appl::IDE::register(lang = lang);
}
