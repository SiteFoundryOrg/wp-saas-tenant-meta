<?php
/**
 * Plugin Name: Protect WP Offload Media (Must Use)
 * Description: Forcibly removes the "Deactivate" link for WP Offload Media Lite, preventing accidental deactivation.
 * Version: 1.0
 * Author: System Administrator
 * Must Use: true
 */

// Uses the 'plugin_action_links' filter to modify the action links beneath the plugin name in the admin list.
add_filter( 'plugin_action_links', 'disable_offload_media_deactivation', 10, 2 );

/**
 * Removes the Deactivate button for the WP Offload Media plugin.
 *
 * @param array $actions An array of action links for the plugin.
 * @param string $plugin_file The path to the plugin file relative to the plugins directory.
 * @return array The modified array of action links.
 */
function disable_offload_media_deactivation( $actions, $plugin_file ) {
    
    // **NOTE: This path is corrected based on your 'ls' output: folder-name/main-file.php**
    $target_plugin = 'wp-amazon-s3-and-cloudfront/wordpress-s3.php';

    // Check if the current plugin being processed is the target plugin
    if ( $plugin_file === $target_plugin ) {
        
        // If the 'deactivate' key exists in the actions array, remove it
        if ( isset( $actions['deactivate'] ) ) {
            unset( $actions['deactivate'] );
        }

        // (Optional enhancement) If the 'edit' key exists, it can also be removed
        // to prevent users from modifying the plugin file directly via the editor.
        // if ( isset( $actions['edit'] ) ) {
        //     unset( $actions['edit'] );
        // }
    }

    return $actions;
}