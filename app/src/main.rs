//! With a command, the command line; without one, the window.

fn main() {
    let args: Vec<String> = std::env::args().skip(1).collect();
    if !args.is_empty() {
        std::process::exit(gallery_syncer::cli::run(args));
    }
    gallery_syncer::window::run();
}
