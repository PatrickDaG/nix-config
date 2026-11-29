{
  symlinkJoin,
  mongodb-server-src,
  mongosh-src,
}:
symlinkJoin {
  pname = "mongodb-bin";
  version = "1.0.1";
  paths = [
    mongodb-server-src
    mongosh-src
  ];
  postBuild = ''
    mv "$out/bin/mongosh" "$out/bin/mongo"
  '';
  meta.platforms = [ "x86_64-linux" ];
}
