<?php
/**
 * Plugin Name: Protect Critical Plugins (Must Use)
 * Description: Forcibly removes the "Deactivate" link for specified critical plugins.
 * Version: 1.0
 * Author: System Administrator
 * Must Use: true
 */

/**
 * General function to protect one or more plugins from being deactivated.
 *
 * @param array|string $plugins Array of plugin paths or a single plugin path.
 */
function protect_plugins_from_deactivation( $plugins ) {
    if ( !is_array($plugins) ) {
        $plugins = [$plugins];
    }

    add_filter( 'plugin_action_links', function($actions, $plugin_file) use ($plugins) {
        if ( in_array( $plugin_file, $plugins, true ) ) {
            if ( isset($actions['deactivate']) ) {
                unset($actions['deactivate']);
            }
            // Optional: remove edit link to prevent plugin file editing
            // if ( isset($actions['edit']) ) {
            //     unset($actions['edit']);
            // }
        }
        return $actions;
    }, 10, 2 );
}

// Usage: list all plugins you want to protect
protect_plugins_from_deactivation([
    'wp-amazon-s3-and-cloudfront/wordpress-s3.php',  // WP Offload Media
    'redis-cache/redis-cache.php',                   // Redis Object Cache (example path)
]);
