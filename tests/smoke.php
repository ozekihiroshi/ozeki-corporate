<?php
// Run with wp eval-file on the isolated WordPress 7.2 fixture.
$theme = wp_get_theme();
if (get_bloginfo('version') !== '7.2' || $theme->get_stylesheet() !== 'ozeki-corporate'
    || $theme->get('Version') !== '0.3.1' || !wp_is_block_theme()) {
    throw new RuntimeException('Unexpected core or active theme');
}
foreach (['front-page', 'page', 'single', '404', 'index', 'archive', 'search'] as $slug) {
    $template = get_block_template('ozeki-corporate//' . $slug);
    if (!$template || !has_blocks($template->content)) {
        throw new RuntimeException('Missing template ' . $slug);
    }
}
$count = 0;
foreach (WP_Block_Patterns_Registry::get_instance()->get_all_registered() as $pattern) {
    if (str_starts_with($pattern['name'], 'ozeki-corporate/') && has_blocks($pattern['content'])) {
        ++$count;
    }
}
if ($count < 21) {
    throw new RuntimeException('Missing theme patterns');
}
echo "7 templates, $count patterns verified\n";
