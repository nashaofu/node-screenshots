export OHOS_SDK_PATH=$OHOS_NDK_HOME

echo "OHOS_SDK_PATH: $OHOS_SDK_PATH"

rustup target add aarch64-unknown-linux-ohos x86_64-unknown-linux-ohos armv7-unknown-linux-ohos

yarn build --target aarch64-unknown-linux-ohos
echo "***************build success************************"
echo "------------------------------------------------"
echo "------------------------------------------------"
echo "------------------------------------------------"
echo "------------------------------------------------"
echo "------------------------------------------------"
echo "------------------------------------------------"
echo "------------------------------------------------"
echo "------------------------------------------------"
echo "------------------------------------------------"
echo "------------------------------------------------"
# yarn build --target x86_64-unknown-linux-ohos
# yarn build --target armv7-unknown-linux-ohos

