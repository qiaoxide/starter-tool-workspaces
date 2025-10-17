set -e

echo "🚀 Starting development setup..."

# 检查 Rust 工具链
echo "📦 Checking Rust toolchain..."
rustc --version
cargo --version

# 安装开发工具
echo "🔧 Installing development tools..."
cargo install cargo-tree

# 运行检查
echo "🔍 Running checks..."
cargo fmt --all -- --check
cargo clippy --all-targets --all-features -- -D warnings

# 运行测试
echo "🧪 Running tests..."
cargo test --workspace

echo "✅ Development setup complete!"