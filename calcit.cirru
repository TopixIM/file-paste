
{}
  :about "|Machine-generated snapshot. Do not edit directly — changes will be overwritten. Use `calcit query` to inspect and `calcit edit`/`calcit tree` to modify. Run `calcit docs agents --contract` before mutations; use `--full` for first orientation or changed contract digest. Manual edits must follow format and schema conventions, then run `calcit edit format`."
  :package |app
  :entries $ {}
    :default $ {} (:init-fn 'app.wasi.web/main!) (:mode :js) (:reload-fn 'app.wasi.web/reload!) (:target :native)
      :modules $ []
      :type-slots $ {} $ :dispatch-op 'app.wasi.web-types/WebOp
    :http $ {} (:init-fn 'app.wasi.http/handle-request) (:mode :native) (:reload-fn 'app.wasi.http/reload!)
      :feature-policy $ {} $ :dynamic :error
      :modules $ []
      :type-slots $ {} $ :dispatch-op 'app.wasi.web-types/WebOp
    :web $ {} (:init-fn 'app.wasi.web/main!) (:mode :js) (:reload-fn 'app.wasi.web/reload!)
      :feature-policy $ {} $ :dynamic :error
      :modules $ []
      :type-slots $ {} $ :dispatch-op 'app.wasi.web-types/WebOp
  :files $ {}
    'app.wasi.config $ %{} 'FileEntry
      :defs $ {}
        'AppConfig $ %{} 'CodeEntry
          :code $ quote $ defstruct AppConfig (:unionid-token String) (:jwt-secret Buffer) (:session-key Buffer) (:cookie-name String)
            :invite-code $ Option String
            :cos $ Option CosConfig
            :dev-mode Bool
          :schema $ quote StructDef
        'CosConfig $ %{} 'CodeEntry
          :code $ quote $ defstruct CosConfig (:secret-id String) (:secret-key String) (:bucket String) (:region String) (:public-base-url String) (:prefix String)
          :schema $ quote StructDef
        'build-app-config $ %{} 'CodeEntry
          :code $ quote $ defn build-app-config (app-env unionid-tok jwt-sec session-key-raw invite-code cos-opt)
            fn-type $ Fn (Option String) (Option String) (Option String) (Option String) (Option String) (Option CosConfig)
              -> $ Result AppConfig String
            let
                dev? $ dev-env? app-env
              match (resolve-secret unionid-tok dev? |file-paste-dev-unionid-token-2026 |UNIONID_AUTH_TOKEN)
                (:err msg) (Result :err msg)
                (:ok resolved-unid)
                  match (resolve-secret jwt-sec dev? |file-paste-dev-jwt-hs256-secret-key-2026! |APP_JWT_SECRET)
                    (:err msg) (Result :err msg)
                    (:ok resolved-jwt-str)
                      let
                          jwt-buf $ .to-utf8-bytes resolved-jwt-str
                        if
                          < (.len jwt-buf) 32
                          Result :err "|APP_JWT_SECRET must be at least 32 UTF-8 bytes for HS256"
                          match
                            resolve-secret session-key-raw dev? |0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef |APP_SESSION_KEY
                            (:err msg) (Result :err msg)
                            (:ok resolved-session-raw)
                              match (parse-session-key resolved-session-raw)
                                (:err msg) (Result :err msg)
                                (:ok session-buf)
                                  Result :ok $ AppConfig :unionid-token resolved-unid :jwt-secret jwt-buf :session-key session-buf :cookie-name |file_paste_session :invite-code (non-empty-opt invite-code) :cos cos-opt :dev-mode dev?
          :schema $ quote $ Fn (Option String) (Option String) (Option String) (Option String) (Option String) (Option CosConfig)
            -> $ Result AppConfig String
          :tests $ [] $ %{} 'TestEntry (:name |config-fail-closed-and-cos-options)
            :code $ quote $ do
              assert= true $ .err? $ app.wasi.config/build-app-config None None None None None None
              assert= true $ .err? $ app.wasi.config/build-app-config (Some |dev) None None (Some |short-key) None None
              match
                app.wasi.config/build-app-config (Some |dev) None None None None None
                (:err msg) (raise msg)
                (:ok cfg)
                  do
                    assert= true $ :dev-mode cfg
                    assert= |file_paste_session $ :cookie-name cfg
                    assert= 32 $ .len $ :session-key cfg
                    assert= None $ :invite-code cfg
                    assert= None $ :cos cfg
              let
                  cos-none $ app.wasi.config/build-cos-config (Some |ak) None (Some |bkt) None None None
                  cos-some $ app.wasi.config/build-cos-config (Some |ak-id) (Some |ak-key) (Some |my-bucket-125) None None None
                assert= None cos-none
                match cos-some
                  (:none) (raise "|expected Some CosConfig")
                  (:some c)
                    do
                      assert= |ap-shanghai $ :region c
                      assert= |https://my-bucket-125.cos.ap-shanghai.myqcloud.com $ :public-base-url c
                      assert= |file-paste/ $ :prefix c
              match
                app.wasi.config/build-app-config (Some |prod) (Some |unid-tok) (Some |0123456789abcdef0123456789abcdef) (Some |0123456789abcdef0123456789abcdef) (Some |secret-invite)
                  app.wasi.config/build-cos-config (Some |ak) (Some |sk) (Some |bkt-125) (Some |ap-beijing) (Some |https://cdn.example.com/) (Some |uploads)
                (:err msg) (raise msg)
                (:ok cfg)
                  do
                    assert= false $ :dev-mode cfg
                    assert= 32 $ .len $ :session-key cfg
                    assert= (Some |secret-invite) (:invite-code cfg)
                    match (:cos cfg)
                      (:none) (raise "|expected configured cos")
                      (:some c)
                        do
                          assert= |ap-beijing $ :region c
                          assert= |https://cdn.example.com $ :public-base-url c
                          assert= |uploads/ $ :prefix c
            :tags $ #{} :pure
        'build-cos-config $ %{} 'CodeEntry
          :code $ quote $ defn build-cos-config (secret-id secret-key bucket region public-base-url prefix)
            fn-type $ Fn (Option String) (Option String) (Option String) (Option String) (Option String) (Option String)
              -> $ Option CosConfig
            match (non-empty-opt secret-id)
              (:none) None
              (:some sid)
                match (non-empty-opt secret-key)
                  (:none) None
                  (:some skey)
                    match (non-empty-opt bucket)
                      (:none) None
                      (:some bkt)
                        let
                            reg $ match (non-empty-opt region)
                              (:none) |ap-shanghai
                              (:some r) r
                            base $ match (non-empty-opt public-base-url)
                              (:none) (str |https:// bkt |.cos. reg |.myqcloud.com)
                              (:some u) (trim-trailing-slash u)
                            pref $ match (non-empty-opt prefix)
                              (:none) |file-paste/
                              (:some p) (normalize-prefix p)
                          Some $ CosConfig :secret-id sid :secret-key skey :bucket bkt :region reg :public-base-url base :prefix pref
          :schema $ quote $ Fn (Option String) (Option String) (Option String) (Option String) (Option String) (Option String)
            -> $ Option CosConfig
        'dev-env? $ %{} 'CodeEntry
          :code $ quote $ defn dev-env? (env-opt)
            fn-type $ Fn (Option String) (-> Bool)
            match env-opt
              (:none) false
              (:some raw)
                let
                    trimmed $ .trim raw "| "
                  or (= trimmed |dev)
                    or (= trimmed |development) (= trimmed |local)
          :schema $ quote $ Fn (Option String) (-> Bool)
        'load-app-config $ %{} 'CodeEntry
          :code $ quote $ defn load-app-config ()
            fn-type $ Fn
              -> $ Result AppConfig String
              :features :env :io
            let
                session-key-env $ match
                  non-empty-opt $ get-env |APP_SESSION_KEY
                  (:some v) (Some v)
                  (:none) (get-env |APP_COOKIE_KEY_HEX)
                cos-opt $ build-cos-config (get-env |COS_SECRET_ID) (get-env |COS_SECRET_KEY) (get-env |COS_BUCKET) (get-env |COS_REGION) (get-env |COS_PUBLIC_BASE_URL) (get-env |COS_PREFIX)
              build-app-config (get-env |APP_ENV) (get-env |UNIONID_AUTH_TOKEN) (get-env |APP_JWT_SECRET) session-key-env (get-env |APP_INVITE_CODE) cos-opt
          :schema $ quote $ Fn
            -> $ Result AppConfig String
            :features :env :io
        'non-empty-opt $ %{} 'CodeEntry
          :code $ quote $ defn non-empty-opt (opt)
            fn-type $ Fn (Option String)
              -> $ Option String
            match opt
              (:none) None
              (:some raw)
                let
                    trimmed $ .trim raw "| "
                  if (.empty? trimmed) None $ Some trimmed
          :schema $ quote $ Fn (Option String)
            -> $ Option String
        'normalize-prefix $ %{} 'CodeEntry
          :code $ quote $ defn normalize-prefix (raw)
            fn-type $ Fn String $ -> String
            let
                trimmed $ .trim raw |/
              if (.empty? trimmed) |file-paste/ $ str trimmed |/
          :schema $ quote $ Fn String (-> String)
        'parse-session-key $ %{} 'CodeEntry
          :code $ quote $ defn parse-session-key (raw)
            fn-type $ Fn String $ -> (Result Buffer String)
            if
              = (.len raw) 64
              match (hex->buffer raw)
                (:ok buf)
                  if
                    = (.len buf) 32
                    Result :ok buf
                    Result :err "|APP_SESSION_KEY decoded hex length must be 32 bytes"
                (:err _)
                  Result :err "|APP_SESSION_KEY (64 chars) is not valid hexadecimal"
              let
                  raw-buf $ .to-utf8-bytes raw
                if
                  = (.len raw-buf) 32
                  Result :ok raw-buf
                  Result :err "|APP_SESSION_KEY must be 64 hex characters or 32 UTF-8 bytes"
          :schema $ quote $ Fn String
            -> $ Result Buffer String
        'resolve-secret $ %{} 'CodeEntry
          :code $ quote $ defn resolve-secret (opt dev? dev-fallback env-name)
            fn-type $ Fn (Option String) Bool String String $ -> (Result String String)
            match (non-empty-opt opt)
              (:some val) (Result :ok val)
              (:none)
                if dev? (Result :ok dev-fallback)
                  Result :err $ str "|missing required secret environment variable " env-name "| (set APP_ENV=dev to allow local development defaults)"
          :schema $ quote $ Fn (Option String) Bool String String
            -> $ Result String String
        'trim-trailing-slash $ %{} 'CodeEntry
          :code $ quote $ defn trim-trailing-slash (raw)
            fn-type $ Fn String $ -> String
            let
                n $ .len raw
              if (<= n 0) raw $ match
                .nth raw $ - n 1
                (:some ch)
                  if (= ch |/)
                    recur $ .slice raw 0 $ Some (- n 1)
                    , raw
                (:none) raw
          :schema $ quote $ Fn String (-> String)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.wasi.config $ :require
          calcit.web.auth :refer $ hex->buffer
    'app.wasi.cos $ %{} 'FileEntry
      :defs $ {}
        'PresignResult $ %{} 'CodeEntry
          :code $ quote $ defstruct PresignResult (:upload-url String) (:public-url String) (:object-key String) (:content-type String)
          :schema $ quote StructDef
        'Sha1State $ %{} 'CodeEntry
          :code $ quote $ defstruct Sha1State (:h0 Number) (:h1 Number) (:h2 Number) (:h3 Number) (:h4 Number)
          :schema $ quote StructDef
        'append-be32 $ %{} 'CodeEntry
          :code $ quote $ defn append-be32 (acc w)
            fn-type $ Fn (List Number) Number $ -> (List Number)
            append
              append
                append
                  append acc $ bit-and (ushr32 w 24) 255
                  bit-and (ushr32 w 16) 255
                bit-and (ushr32 w 8) 255
              bit-and w 255
          :schema $ quote $ Fn (List Number) Number
            -> $ List Number
        'build-presigned-put $ %{} 'CodeEntry
          :code $ quote $ defn build-presigned-put (cos-cfg username raw-file-name content-type now-ms rand-token)
            fn-type $ Fn CosConfig String String String Number String $ -> PresignResult
            let
                safe-user $ sanitize-path-segment username |user
                safe-name $ sanitize-filename raw-file-name
                object-key $ str (:prefix cos-cfg) safe-user |/ now-ms |- rand-token |- safe-name
                host $ str (:bucket cos-cfg) |.cos. (:region cos-cfg) |.myqcloud.com
                uri-path $ str |/ object-key
                start-s $ floor $ &/ now-ms 1000
                end-s $ &+ start-s 600
                key-time $ str start-s |; end-s
                sign-key $ hmac-sha1 (:secret-key cos-cfg) key-time
                http-string $ str "|put\n" uri-path "|\n\nhost=" host "|\n"
                string-to-sign $ str "|sha1\n" key-time "|\n" (sha1 http-string) "|\n"
                signature $ hmac-sha1 sign-key string-to-sign
                upload-url $ str |https:// host uri-path |?q-sign-algorithm=sha1&q-ak= (:secret-id cos-cfg) |&q-sign-time= key-time |&q-key-time= key-time |&q-header-list=host&q-url-param-list=&q-signature= signature
                public-url $ str (:public-base-url cos-cfg) |/ object-key
                resolved-ct $ if
                  .empty? $ .trim content-type "| "
                  , |application/octet-stream $ .trim content-type "| "
              PresignResult :upload-url upload-url :public-url public-url :object-key object-key :content-type resolved-ct
          :schema $ quote $ Fn CosConfig String String String Number String (-> PresignResult)
          :tests $ [] $ %{} 'TestEntry (:name |cos-presign-url-structure)
            :code $ quote $ let
                cos-cfg $ app.wasi.config/CosConfig :secret-id |AKIDtest123 :secret-key |SecretKeyXYZ :bucket |files-1250000000 :region |ap-shanghai :public-base-url |https://cos-sh.tiye.me :prefix |file-paste/
                res $ app.wasi.cos/build-presigned-put cos-cfg |alice "|my screenshot (1).png" |image/png 1700000000000 |abcd1234
              assert= |file-paste/alice/1700000000000-abcd1234-my_screenshot__1_.png $ :object-key res
              assert= |https://cos-sh.tiye.me/file-paste/alice/1700000000000-abcd1234-my_screenshot__1_.png $ :public-url res
              assert= |image/png $ :content-type res
              assert= true $ .starts-with? (:upload-url res) |https://files-1250000000.cos.ap-shanghai.myqcloud.com/file-paste/alice/1700000000000-abcd1234-my_screenshot__1_.png?q-sign-algorithm=sha1&q-ak=AKIDtest123&q-sign-time=1700000000;1700000600&q-key-time=1700000000;1700000600&q-header-list=host&q-url-param-list=&q-signature=
            :tags $ #{} :pure
        'concat-bytes $ %{} 'CodeEntry
          :code $ quote $ defn concat-bytes (xs ys)
            fn-type $ Fn (List Number) (List Number)
              -> $ List Number
            concat-bytes-loop ys 0 (&list:count ys) xs
          :schema $ quote $ Fn (List Number) (List Number)
            -> $ List Number
        'concat-bytes-loop $ %{} 'CodeEntry
          :code $ quote $ defn concat-bytes-loop (ys i n acc)
            fn-type $ Fn (List Number) Number Number (List Number)
              -> $ List Number
            if (&>= i n) acc $ recur ys (&+ i 1) n $ append acc (num-at ys i)
          :schema $ quote $ Fn (List Number) Number Number (List Number)
            -> $ List Number
        'hmac-sha1 $ %{} 'CodeEntry
          :code $ quote $ defn hmac-sha1 (key msg)
            fn-type $ Fn String String $ -> String
            let
                digest $ hmac-sha1-bytes (string->utf8-bytes key) (string->utf8-bytes msg)
              bytes->hex digest 0 20 |
          :schema $ quote $ Fn String String (-> String)
          :tests $ [] $ %{} 'TestEntry (:name |rfc2202-hmac-sha1-vectors)
            :code $ quote $ do
              assert= |a9993e364706816aba3e25717850c26c9cd0d89d $ app.wasi.cos/sha1 |abc
              assert= |da39a3ee5e6b4b0d3255bfef95601890afd80709 $ app.wasi.cos/sha1 |
              assert= |effcdf6ae5eb2fa2d27416d5f184df9c259a7c79 $ app.wasi.cos/hmac-sha1 |Jefe "|what do ya want for nothing?"
              assert= |b617318655057264e28bc0b6fb378c8ef146be00 $ calcit.std.pure/bytes->hex
                app.wasi.cos/hmac-sha1-bytes
                  [] 11 11 11 11 11 11 11 11 11 11 11 11 11 11 11 11 11 11 11 11
                  calcit.std.pure/string->utf8-bytes "|Hi There"
                , 0 20 |
            :tags $ #{} :pure
        'hmac-sha1-bytes $ %{} 'CodeEntry
          :code $ quote $ defn hmac-sha1-bytes (key-bytes msg-bytes)
            fn-type $ Fn (List Number) (List Number)
              -> $ List Number
            let
                k0 $ if
                  &> (&list:count key-bytes) 64
                  sha1-bytes key-bytes
                  , key-bytes
                k64 $ pad-key-64 k0
                ipad $ xor-bytes k64 54 0 64 $ []
                opad $ xor-bytes k64 92 0 64 $ []
                inner $ sha1-bytes $ concat-bytes ipad msg-bytes
              sha1-bytes $ concat-bytes opad inner
          :schema $ quote $ Fn (List Number) (List Number)
            -> $ List Number
        'num-at $ %{} 'CodeEntry
          :code $ quote $ defn num-at (xs i)
            fn-type $ Fn (List Number) Number $ -> Number
            match (.get xs i)
              (:some v) v
              (:none) 0
          :schema $ quote $ Fn (List Number) Number (-> Number)
        'pad-key-64 $ %{} 'CodeEntry
          :code $ quote $ defn pad-key-64 (bs)
            fn-type $ Fn (List Number)
              -> $ List Number
            if
              &>= (&list:count bs) 64
              , bs $ recur $ append bs 0
          :schema $ quote $ Fn (List Number)
            -> $ List Number
        'presign-get-url $ %{} 'CodeEntry
          :code $ quote $ defn presign-get-url (secret-id secret-key bucket region object-key now-sec ttl-sec)
            fn-type $ Fn String String String String String Number Number $ -> String
            let
                host $ str bucket |.cos. region |.myqcloud.com
                uri-path $ if (.starts-with? object-key |/) object-key $ str |/ object-key
                start-s $ floor now-sec
                end-s $ &+ start-s $ floor ttl-sec
                key-time $ str start-s |; end-s
                sign-key $ hmac-sha1 secret-key key-time
                http-string $ str "|get\n" uri-path "|\n\nhost=" host "|\n"
                string-to-sign $ str "|sha1\n" key-time "|\n" (sha1 http-string) "|\n"
                signature $ hmac-sha1 sign-key string-to-sign
              str |https:// host uri-path |?q-sign-algorithm=sha1&q-ak= secret-id |&q-sign-time= key-time |&q-key-time= key-time |&q-header-list=host&q-url-param-list=&q-signature= signature
          :schema $ quote $ Fn String String String String String Number Number (-> String)
          :tests $ [] $ %{} 'TestEntry (:name |cos-presign-get-url-structure)
            :code $ quote $ let
                url $ app.wasi.cos/presign-get-url |AKIDtest123 |SecretKeyXYZ |tiye-cn-1306748783 |ap-shanghai |file-paste/alice/demo.png 1700000000 86400
                expected-prefix |https://tiye-cn-1306748783.cos.ap-shanghai.myqcloud.com/file-paste/alice/demo.png?q-sign-algorithm=sha1&q-ak=AKIDtest123&q-sign-time=1700000000;1700086400&q-key-time=1700000000;1700086400&q-header-list=host&q-url-param-list=&q-signature=
              assert= true $ .starts-with? url expected-prefix
              assert=
                &+ (.len expected-prefix) 40
                .len url
            :tags $ #{} :pure
        'rotl32 $ %{} 'CodeEntry
          :code $ quote $ defn rotl32 (x n)
            fn-type $ Fn Number Number $ -> Number
            bit-or (bit-shl x n)
              ushr32 x $ &- 32 n
          :schema $ quote $ Fn Number Number (-> Number)
        'safe-char? $ %{} 'CodeEntry
          :code $ quote $ defn safe-char? (ch)
            fn-type $ Fn String $ -> Bool
            let
                bs $ string->utf8-bytes ch
              if
                not $ = (&list:count bs) 1
                , false $ let
                    code $ num-at bs 0
                  or
                    and (>= code 48) (<= code 57)
                    or
                      and (>= code 65) (<= code 90)
                      or
                        and (>= code 97) (<= code 122)
                        or (= code 45)
                          or (= code 46) (= code 95)
          :schema $ quote $ Fn String (-> Bool)
        'sanitize-filename $ %{} 'CodeEntry
          :code $ quote $ defn sanitize-filename (raw)
            fn-type $ Fn String $ -> String
            let
                cleaned $ sanitize-loop (.trim raw "| ") 0
                  .len $ .trim raw "| "
                  , |
                trimmed $ .trim cleaned |.
              if (.empty? trimmed) |file.bin $ if
                > (.len trimmed) 96
                .slice trimmed 0 $ Some 96
                , trimmed
          :schema $ quote $ Fn String (-> String)
        'sanitize-loop $ %{} 'CodeEntry
          :code $ quote $ defn sanitize-loop (s i n acc)
            fn-type $ Fn String Number Number String $ -> String
            if (&>= i n) acc $ let
                next-ch $ match (.nth s i)
                  (:some ch)
                    if (safe-char? ch) ch |_
                  (:none) |_
              recur s (&+ i 1) n $ str acc next-ch
          :schema $ quote $ Fn String Number Number String (-> String)
        'sanitize-path-segment $ %{} 'CodeEntry
          :code $ quote $ defn sanitize-path-segment (raw fallback)
            fn-type $ Fn String String $ -> String
            let
                trimmed $ .trim raw "| "
                cleaned $ sanitize-loop trimmed 0 (.len trimmed) |
              if (.empty? cleaned) fallback cleaned
          :schema $ quote $ Fn String String (-> String)
        'sha1 $ %{} 'CodeEntry
          :code $ quote $ defn sha1 (s)
            fn-type $ Fn String $ -> String
            let
                digest $ sha1-bytes $ string->utf8-bytes s
              bytes->hex digest 0 20 |
          :schema $ quote $ Fn String (-> String)
        'sha1-bytes $ %{} 'CodeEntry
          :code $ quote $ defn sha1-bytes (bs)
            fn-type $ Fn (List Number)
              -> $ List Number
            let
                padded $ sha1-pad-bytes bs
                init-st $ Sha1State :h0 1732584193 :h1 -271733879 :h2 -1732584194 :h3 271733878 :h4 -1009589776
                final-st $ sha1-process-blocks padded 0 (&list:count padded) init-st
              append-be32
                append-be32
                  append-be32
                    append-be32
                      append-be32 ([]) (:h0 final-st)
                      :h1 final-st
                    :h2 final-st
                  :h3 final-st
                :h4 final-st
          :schema $ quote $ Fn (List Number)
            -> $ List Number
        'sha1-pad-bytes $ %{} 'CodeEntry
          :code $ quote $ defn sha1-pad-bytes (bs)
            fn-type $ Fn (List Number)
              -> $ List Number
            let
                bit-len $ &* (&list:count bs) 8
                hi $ floor $ &/ bit-len 4294967296
                lo $ &- bit-len $ &* hi 4294967296
                padded $ sha1-zero-pad $ append bs 128
                b0 $ bit-and (ushr32 hi 24) 255
                b1 $ bit-and (ushr32 hi 16) 255
                b2 $ bit-and (ushr32 hi 8) 255
                b3 $ bit-and hi 255
                b4 $ bit-and (ushr32 lo 24) 255
                b5 $ bit-and (ushr32 lo 16) 255
                b6 $ bit-and (ushr32 lo 8) 255
                b7 $ bit-and lo 255
              append
                append
                  append
                    append
                      append
                        append
                          append (append padded b0) b1
                          , b2
                        , b3
                      , b4
                    , b5
                  , b6
                , b7
          :schema $ quote $ Fn (List Number)
            -> $ List Number
        'sha1-process-blocks $ %{} 'CodeEntry
          :code $ quote $ defn sha1-process-blocks (padded offset total st)
            fn-type $ Fn (List Number) Number Number Sha1State $ -> Sha1State
            if (&>= offset total) st $ let
                w16 $ sha1-schedule-init padded offset 0 $ []
                w80 $ sha1-schedule-expand w16 16
                round-st $ sha1-round 0 st w80
                nh0 $ add32 (:h0 st) (:h0 round-st)
                nh1 $ add32 (:h1 st) (:h1 round-st)
                nh2 $ add32 (:h2 st) (:h2 round-st)
                nh3 $ add32 (:h3 st) (:h3 round-st)
                nh4 $ add32 (:h4 st) (:h4 round-st)
                next-st $ Sha1State :h0 nh0 :h1 nh1 :h2 nh2 :h3 nh3 :h4 nh4
              recur padded (&+ offset 64) total next-st
          :schema $ quote $ Fn (List Number) Number Number Sha1State (-> Sha1State)
        'sha1-round $ %{} 'CodeEntry
          :code $ quote $ defn sha1-round (i st w)
            fn-type $ Fn Number Sha1State (List Number) (-> Sha1State)
            if (&>= i 80) st $ let
                a $ :h0 st
                b $ :h1 st
                c $ :h2 st
                d $ :h3 st
                e $ :h4 st
                f $ cond
                    < i 20
                    bit-or (bit-and b c)
                      bit-and (bit-not b) d
                  (< i 40)
                    bit-xor b $ bit-xor c d
                  (< i 60)
                    bit-or (bit-and b c)
                      bit-or (bit-and b d) (bit-and c d)
                  true $ bit-xor b $ bit-xor c d
                k $ cond
                    < i 20
                    , 1518500249
                  (< i 40) 1859775393
                  (< i 60) -1894007588
                  true -899497514
                temp $ add32
                  add32
                    add32 (rotl32 a 5) f
                    add32 e k
                  num-at w i
                next-st $ Sha1State :h0 temp :h1 a :h2 (rotl32 b 30) :h3 c :h4 d
              recur (&+ i 1) next-st w
          :schema $ quote $ Fn Number Sha1State (List Number) (-> Sha1State)
        'sha1-schedule-expand $ %{} 'CodeEntry
          :code $ quote $ defn sha1-schedule-expand (w i)
            fn-type $ Fn (List Number) Number $ -> (List Number)
            if (&>= i 80) w $ let
                x $ bit-xor
                  bit-xor
                    num-at w $ &- i 3
                    num-at w $ &- i 8
                  bit-xor
                    num-at w $ &- i 14
                    num-at w $ &- i 16
                next-w $ rotl32 x 1
              recur (append w next-w) (&+ i 1)
          :schema $ quote $ Fn (List Number) Number
            -> $ List Number
        'sha1-schedule-init $ %{} 'CodeEntry
          :code $ quote $ defn sha1-schedule-init (bs offset i acc)
            fn-type $ Fn (List Number) Number Number (List Number)
              -> $ List Number
            if (&>= i 16) acc $ let
                base $ &+ offset $ &* i 4
                b0 $ num-at bs base
                b1 $ num-at bs $ &+ base 1
                b2 $ num-at bs $ &+ base 2
                b3 $ num-at bs $ &+ base 3
                w $ bit-or (bit-shl b0 24)
                  bit-or (bit-shl b1 16)
                    bit-or (bit-shl b2 8) b3
              recur bs offset (&+ i 1) (append acc w)
          :schema $ quote $ Fn (List Number) Number Number (List Number)
            -> $ List Number
        'sha1-zero-pad $ %{} 'CodeEntry
          :code $ quote $ defn sha1-zero-pad (bs)
            fn-type $ Fn (List Number)
              -> $ List Number
            if
              =
                bit-and (&list:count bs) 63
                , 56
              , bs $ recur $ append bs 0
          :schema $ quote $ Fn (List Number)
            -> $ List Number
        'xor-bytes $ %{} 'CodeEntry
          :code $ quote $ defn xor-bytes (bs mask i n acc)
            fn-type $ Fn (List Number) Number Number Number (List Number)
              -> $ List Number
            if (&>= i n) acc $ recur bs mask (&+ i 1) n $ append acc
              bit-xor (num-at bs i) mask
          :schema $ quote $ Fn (List Number) Number Number Number (List Number)
            -> $ List Number
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.wasi.cos $ :require
          app.wasi.config :refer $ CosConfig
          calcit.std.pure :refer $ add32 bytes->hex string->utf8-bytes ushr32
    'app.wasi.db $ %{} 'FileEntry
      :defs $ {}
        'db-create-file $ %{} 'CodeEntry
          :code $ quote $ defn db-create-file
            backend req-id owner file-name mime-type file-size public-url object-key note created-at-ms
            fn-type $ Fn UnidBackend String String String String Number String String String Number
              -> $ Result FileItemRecord UnidError
              :features :io
            let?
                fid $ db-next-id-from-query backend (str req-id |-next-fid) "|from files\naggregate { max_id = max id }"
              let
                  item $ FileItemRecord :id fid :owner-username owner :file-name file-name :mime-type mime-type :file-size file-size :public-url public-url :object-key object-key :note note :created-at-ms created-at-ms
                  q $ with-param
                    query-request (str req-id |-ins-file) "|insert files $row\nreturning"
                    , |row $ encode-file-row item
                let?
                    resp $ execute-backend backend q
                  match
                    .first $ :rows resp
                    (:none)
                      Result :err $ decode-err "|insert files returned no rows"
                    (:some row)
                      match (decode-file-row row)
                        (:err msg)
                          Result :err $ decode-err msg
                        (:ok saved) (Result :ok saved)
          :schema $ quote $ Fn UnidBackend String String String String Number String String String Number
            -> $ Result FileItemRecord UnidError
            :features :io
        'db-delete-file $ %{} 'CodeEntry
          :code $ quote $ defn db-delete-file (backend req-id id owner)
            fn-type $ Fn UnidBackend String Number String
              -> $ Result Bool UnidError
              :features :io
            let
                q $ with-params
                  query-request (str req-id |-del-file) "|delete files\nfilter id == $id && owner_username == $owner\nreturning"
                  {}
                    |id $ unid-int id
                    |owner $ unid-text owner
              let?
                  resp $ execute-backend backend q
                Result :ok $ >
                  .len $ :rows resp
                  , 0
          :schema $ quote $ Fn UnidBackend String Number String
            -> $ Result Bool UnidError
            :features :io
        'db-find-user-by-username $ %{} 'CodeEntry
          :code $ quote $ defn db-find-user-by-username (backend req-id username)
            fn-type $ Fn UnidBackend String String
              -> $ Result (Option UserRecord) UnidError
              :features :io
            let
                q $ with-param
                  query-request (str req-id |-find-user) "|from users\nfilter username == $username\ntake 1"
                  , |username $ unid-text username
              let?
                  resp $ execute-backend backend q
                match
                  .first $ :rows resp
                  (:none) (Result :ok None)
                  (:some row)
                    match (decode-user-row row)
                      (:err msg)
                        Result :err $ decode-err msg
                      (:ok u)
                        Result :ok $ Some u
          :schema $ quote $ Fn UnidBackend String String
            -> $ Result (Option UserRecord) UnidError
            :features :io
        'db-health $ %{} 'CodeEntry
          :code $ quote $ defn db-health (backend)
            fn-type $ Fn UnidBackend
              -> $ Result HealthStatus UnidError
              :features :io
            health-backend backend
          :schema $ quote $ Fn UnidBackend
            -> $ Result HealthStatus UnidError
            :features :io
        'db-insert-user $ %{} 'CodeEntry
          :code $ quote $ defn db-insert-user (backend req-id username nickname password-hash created-at-ms)
            fn-type $ Fn UnidBackend String String String String Number
              -> $ Result UserRecord UnidError
              :features :io
            let?
                uid $ db-next-id-from-query backend (str req-id |-next-uid) "|from users\naggregate { max_id = max id }"
              let
                  u $ UserRecord :id uid :username username :nickname nickname :password-hash password-hash :created-at-ms created-at-ms
                  q $ with-param
                    query-request (str req-id |-ins-user) "|insert users $row\nreturning"
                    , |row $ encode-user-row u
                let?
                    resp $ execute-backend backend q
                  match
                    .first $ :rows resp
                    (:none)
                      Result :err $ decode-err "|insert users returned no rows"
                    (:some row)
                      match (decode-user-row row)
                        (:err msg)
                          Result :err $ decode-err msg
                        (:ok saved) (Result :ok saved)
          :schema $ quote $ Fn UnidBackend String String String String Number
            -> $ Result UserRecord UnidError
            :features :io
        'db-list-files $ %{} 'CodeEntry
          :code $ quote $ defn db-list-files (backend req-id owner)
            fn-type $ Fn UnidBackend String String
              -> $ Result (List FileItemRecord) UnidError
              :features :io
            let
                q $ with-param
                  query-request (str req-id |-list-files) "|from files\nfilter owner_username == $owner\nsort -created_at_ms"
                  , |owner $ unid-text owner
              match (execute-backend backend q)
                (:err err) (Result :err err)
                (:ok resp)
                  decode-file-rows-loop (:rows resp) 0
                    .len $ :rows resp
                    []
          :schema $ quote $ Fn UnidBackend String String
            -> $ Result (List FileItemRecord) UnidError
            :features :io
        'db-next-id-from-query $ %{} 'CodeEntry
          :code $ quote $ defn db-next-id-from-query (backend req-id query-src)
            fn-type $ Fn UnidBackend String String
              -> $ Result Number UnidError
              :features :io
            let
                q $ query-request req-id query-src
              match (execute-backend backend q)
                (:err err) (Result :err err)
                (:ok resp)
                  match
                    .first $ :rows resp
                    (:none) (Result :ok 1)
                    (:some row)
                      match (decode-opt-int-col row |max_id)
                        (:err msg)
                          Result :err $ decode-err msg
                        (:ok max-opt)
                          match max-opt
                            (:none) (Result :ok 1)
                            (:some max-val)
                              Result :ok $ + max-val 1
          :schema $ quote $ Fn UnidBackend String String
            -> $ Result Number UnidError
            :features :io
        'decode-err $ %{} 'CodeEntry
          :code $ quote $ defn decode-err (msg)
            fn-type $ Fn String $ -> UnidError
            unid-error |E_DECODE msg
          :schema $ quote $ Fn String (-> UnidError)
        'decode-file-rows-loop $ %{} 'CodeEntry
          :code $ quote $ defn decode-file-rows-loop (rows i n acc)
            fn-type $ Fn
              List $ Map String UnidValue
              , Number Number (List FileItemRecord)
                -> $ Result (List FileItemRecord) UnidError
            if (>= i n) (Result :ok acc)
              match (.get rows i)
                (:none) (Result :ok acc)
                (:some row)
                  match (decode-file-row row)
                    (:err msg)
                      Result :err $ decode-err msg
                    (:ok item)
                      recur rows (+ i 1) n $ append acc item
          :schema $ quote $ Fn
            List $ Map String UnidValue
            , Number Number (List FileItemRecord)
              -> $ Result (List FileItemRecord) UnidError
        'file-paste-wasi-backend $ %{} 'CodeEntry
          :code $ quote $ defn file-paste-wasi-backend (cfg)
            fn-type $ Fn AppConfig $ -> UnidBackend
            wasi-backend $ with-bearer-token (default-client-config) (:unionid-token cfg)
          :schema $ quote $ Fn AppConfig (-> UnidBackend)
        'unid-error->api-error $ %{} 'CodeEntry
          :code $ quote $ defn unid-error->api-error (err req-id)
            fn-type $ Fn UnidError String $ -> ApiError
            let
                code $ :code err
                msg $ :message err
                base $ cond
                    or (= code |E_UNIQUE) (= code |E_CONFLICT)
                    ApiError :status (assert-type 409 UInt16) :code |conflict :message msg :request-id None
                  (or (= code |E_VALIDATION) (= code |E_SYNTAX))
                    bad-request msg
                  true $ bad-gateway $ str "|database error (" code "|): " msg
              with-error-request-id base req-id
          :schema $ quote $ Fn UnidError String (-> ApiError)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.wasi.db $ :require
          app.wasi.config :refer $ AppConfig
          app.wasi.domain :refer $ FileItemRecord UserRecord decode-file-row decode-opt-int-col decode-user-row encode-file-row encode-user-row
          calcit.web.http :refer $ ApiError bad-gateway bad-request with-error-request-id
          unionid.client :refer $ UnidBackend execute-backend health-backend wasi-backend
          unionid.protocol :refer $ HealthStatus UnidError query-request unid-error with-param with-params
          unionid.wasi :refer $ default-client-config with-bearer-token
          unionid.wire :refer $ UnidValue unid-int unid-text
    'app.wasi.domain $ %{} 'FileEntry
      :defs $ {}
        'AuthUser $ %{} 'CodeEntry
          :code $ quote $ defstruct AuthUser (:id Number) (:username String) (:nickname String)
          :schema $ quote StructDef
        'FileItemRecord $ %{} 'CodeEntry
          :code $ quote $ defstruct FileItemRecord (:id Number) (:owner-username String) (:file-name String) (:mime-type String) (:file-size Number) (:public-url String) (:object-key String) (:note String) (:created-at-ms Number)
          :schema $ quote StructDef
        'HealthInfo $ %{} 'CodeEntry
          :code $ quote $ defstruct HealthInfo (:ok Bool) (:db-ok Bool) (:read-only Bool) (:cos-configured Bool)
          :schema $ quote StructDef
        'PresignInfo $ %{} 'CodeEntry
          :code $ quote $ defstruct PresignInfo (:upload-url String) (:public-url String) (:object-key String) (:content-type String)
          :schema $ quote StructDef
        'UserRecord $ %{} 'CodeEntry
          :code $ quote $ defstruct UserRecord (:id Number) (:username String) (:nickname String) (:password-hash String) (:created-at-ms Number)
          :schema $ quote StructDef
        'decode-file-row $ %{} 'CodeEntry
          :code $ quote $ defn decode-file-row (row)
            fn-type $ Fn (Map String UnidValue)
              -> $ Result FileItemRecord String
            let?
                id $ row-safe-int row |id
                owner $ row-text row |owner_username
                file-name $ row-text row |file_name
                mime-type $ row-text row |mime_type
                file-size $ row-safe-int row |file_size
                public-url $ row-text row |public_url
                object-key $ row-text row |object_key
                note $ row-text row |note
                created-at-ms $ row-safe-int row |created_at_ms
              Result :ok $ FileItemRecord :id id :owner-username owner :file-name file-name :mime-type mime-type :file-size file-size :public-url public-url :object-key object-key :note note :created-at-ms created-at-ms
          :schema $ quote $ Fn (Map String UnidValue)
            -> $ Result FileItemRecord String
        'decode-opt-int-col $ %{} 'CodeEntry
          :code $ quote $ defn decode-opt-int-col (row col)
            fn-type $ Fn (Map String UnidValue) String $ ->
              Result (Option Number) String
            match (row-option row col)
              (:err msg) (Result :err msg)
              (:ok opt-val)
                match opt-val
                  (:none) (Result :ok None)
                  (:some inner)
                    let
                        tmp $ {} $ |v inner
                      match (row-safe-int tmp |v)
                        (:err msg) (Result :err msg)
                        (:ok n)
                          Result :ok $ Some n
          :schema $ quote $ Fn (Map String UnidValue) String
            -> $ Result (Option Number) String
        'decode-user-row $ %{} 'CodeEntry
          :code $ quote $ defn decode-user-row (row)
            fn-type $ Fn (Map String UnidValue)
              -> $ Result UserRecord String
            let?
                id $ row-safe-int row |id
                username $ row-text row |username
                nickname $ row-text row |nickname
                phc $ row-text row |password_hash
                created-at-ms $ row-safe-int row |created_at_ms
              Result :ok $ UserRecord :id id :username username :nickname nickname :password-hash phc :created-at-ms created-at-ms
          :schema $ quote $ Fn (Map String UnidValue)
            -> $ Result UserRecord String
        'encode-file-row $ %{} 'CodeEntry
          :code $ quote $ defn encode-file-row (f)
            fn-type $ Fn FileItemRecord $ -> UnidValue
            unid-record $ {}
              |id $ unid-int $ :id f
              |owner_username $ unid-text $ :owner-username f
              |file_name $ unid-text $ :file-name f
              |mime_type $ unid-text $ :mime-type f
              |file_size $ unid-int $ :file-size f
              |public_url $ unid-text $ :public-url f
              |object_key $ unid-text $ :object-key f
              |note $ unid-text $ :note f
              |created_at_ms $ unid-int $ :created-at-ms f
          :schema $ quote $ Fn FileItemRecord (-> UnidValue)
        'encode-user-row $ %{} 'CodeEntry
          :code $ quote $ defn encode-user-row (u)
            fn-type $ Fn UserRecord $ -> UnidValue
            unid-record $ {}
              |id $ unid-int $ :id u
              |username $ unid-text $ :username u
              |nickname $ unid-text $ :nickname u
              |password_hash $ unid-text $ :password-hash u
              |created_at_ms $ unid-int $ :created-at-ms u
          :schema $ quote $ Fn UserRecord (-> UnidValue)
        'expect-json-object $ %{} 'CodeEntry
          :code $ quote $ defn expect-json-object (doc)
            fn-type $ Fn JsonValue $ ->
              Result (Map String JsonValue) String
            match doc
              (:object m) (Result :ok m)
              _ $ Result :err "|expected JSON object"
          :schema $ quote $ Fn JsonValue
            -> $ Result (Map String JsonValue) String
        'file->json $ %{} 'CodeEntry
          :code $ quote $ defn file->json (f)
            fn-type $ Fn FileItemRecord $ -> JsonValue
            JsonValue :object $ {}
              |id $ JsonValue :number $ :id f
              |owner_username $ JsonValue :string $ :owner-username f
              |file_name $ JsonValue :string $ :file-name f
              |mime_type $ JsonValue :string $ :mime-type f
              |file_size $ JsonValue :number $ :file-size f
              |public_url $ JsonValue :string $ :public-url f
              |object_key $ JsonValue :string $ :object-key f
              |note $ JsonValue :string $ :note f
              |created_at_ms $ JsonValue :number $ :created-at-ms f
          :schema $ quote $ Fn FileItemRecord (-> JsonValue)
        'has-whitespace-loop $ %{} 'CodeEntry
          :code $ quote $ defn has-whitespace-loop (s i n)
            fn-type $ Fn String Number Number $ -> Bool
            if (>= i n) false $ match (.nth s i)
              (:none) false
              (:some ch)
                if
                  or (= ch "| ")
                    or (= ch "|\t")
                      or (= ch "|\n") (= ch "|")
                  , true $ recur s (+ i 1) n
          :schema $ quote $ Fn String Number Number (-> Bool)
        'json->auth-user $ %{} 'CodeEntry
          :code $ quote $ defn json->auth-user (doc)
            fn-type $ Fn JsonValue $ -> (Result AuthUser String)
            let?
                obj $ expect-json-object doc
                id $ json-req-number obj |id
                username $ json-req-string obj |username
                nickname $ json-req-string obj |nickname
              Result :ok $ AuthUser :id id :username username :nickname nickname
          :schema $ quote $ Fn JsonValue
            -> $ Result AuthUser String
        'json->file-item $ %{} 'CodeEntry
          :code $ quote $ defn json->file-item (doc)
            fn-type $ Fn JsonValue $ -> (Result FileItemRecord String)
            let?
                obj $ expect-json-object doc
                id $ json-req-number obj |id
                owner $ json-req-string obj |owner_username
                file-name $ json-req-string obj |file_name
                mime-type $ json-req-string obj |mime_type
                file-size $ json-req-number obj |file_size
                public-url $ json-req-string obj |public_url
                object-key $ json-req-string obj |object_key
                note $ json-opt-string obj |note |
                created-at-ms $ json-req-number obj |created_at_ms
              Result :ok $ FileItemRecord :id id :owner-username owner :file-name file-name :mime-type mime-type :file-size file-size :public-url public-url :object-key object-key :note note :created-at-ms created-at-ms
          :schema $ quote $ Fn JsonValue
            -> $ Result FileItemRecord String
        'json->file-items-loop $ %{} 'CodeEntry
          :code $ quote $ defn json->file-items-loop (xs i n acc)
            fn-type $ Fn (List JsonValue) Number Number (List FileItemRecord)
              -> $ Result (List FileItemRecord) String
            if (>= i n) (Result :ok acc)
              match (.get xs i)
                (:none) (Result :ok acc)
                (:some item)
                  match (json->file-item item)
                    (:err msg) (Result :err msg)
                    (:ok f)
                      recur xs (+ i 1) n $ append acc f
          :schema $ quote $ Fn (List JsonValue) Number Number (List FileItemRecord)
            -> $ Result (List FileItemRecord) String
        'json->health-info $ %{} 'CodeEntry
          :code $ quote $ defn json->health-info (doc)
            fn-type $ Fn JsonValue $ -> (Result HealthInfo String)
            let?
                obj $ expect-json-object doc
                ok? $ json-req-bool obj |ok
              let
                  cos? $ json-opt-bool obj |cos_configured false
                match (.get obj |db)
                  (:none)
                    Result :ok $ HealthInfo :ok ok? :db-ok ok? :read-only false :cos-configured cos?
                  (:some db-doc)
                    let?
                        db-obj $ expect-json-object db-doc
                        db-ok? $ json-req-bool db-obj |ok
                      let
                          ro? $ json-opt-bool db-obj |read_only false
                        Result :ok $ HealthInfo :ok ok? :db-ok db-ok? :read-only ro? :cos-configured cos?
          :schema $ quote $ Fn JsonValue
            -> $ Result HealthInfo String
        'json->presign-info $ %{} 'CodeEntry
          :code $ quote $ defn json->presign-info (doc)
            fn-type $ Fn JsonValue $ -> (Result PresignInfo String)
            let?
                obj $ expect-json-object doc
                upload-url $ json-req-string obj |upload_url
                public-url $ json-req-string obj |public_url
                object-key $ json-req-string obj |object_key
                content-type $ json-req-string obj |content_type
              Result :ok $ PresignInfo :upload-url upload-url :public-url public-url :object-key object-key :content-type content-type
          :schema $ quote $ Fn JsonValue
            -> $ Result PresignInfo String
        'json-opt-bool $ %{} 'CodeEntry
          :code $ quote $ defn json-opt-bool (obj key default-val)
            fn-type $ Fn (Map String JsonValue) String Bool $ -> Bool
            match (.get obj key)
              (:none) default-val
              (:some v)
                match v
                  (:bool b) b
                  _ default-val
          :schema $ quote $ Fn (Map String JsonValue) String Bool (-> Bool)
        'json-opt-string $ %{} 'CodeEntry
          :code $ quote $ defn json-opt-string (obj key default-val)
            fn-type $ Fn (Map String JsonValue) String String $ -> (Result String String)
            match (.get obj key)
              (:none) (Result :ok default-val)
              (:some v)
                match v
                  (:null) (Result :ok default-val)
                  (:string s) (Result :ok s)
                  _ $ Result :err $ str "|field '" key "' must be a string"
          :schema $ quote $ Fn (Map String JsonValue) String String
            -> $ Result String String
        'json-req-array $ %{} 'CodeEntry
          :code $ quote $ defn json-req-array (obj key)
            fn-type $ Fn (Map String JsonValue) String $ ->
              Result (List JsonValue) String
            match (.get obj key)
              (:none)
                Result :err $ str "|missing array field '" key '
              (:some v)
                match v
                  (:array xs) (Result :ok xs)
                  _ $ Result :err $ str "|invalid array field '" key '
          :schema $ quote $ Fn (Map String JsonValue) String
            -> $ Result (List JsonValue) String
        'json-req-bool $ %{} 'CodeEntry
          :code $ quote $ defn json-req-bool (obj key)
            fn-type $ Fn (Map String JsonValue) String $ -> (Result Bool String)
            match (.get obj key)
              (:none)
                Result :err $ str "|missing bool field '" key '
              (:some v)
                match v
                  (:bool b) (Result :ok b)
                  _ $ Result :err $ str "|invalid bool field '" key '
          :schema $ quote $ Fn (Map String JsonValue) String
            -> $ Result Bool String
        'json-req-number $ %{} 'CodeEntry
          :code $ quote $ defn json-req-number (obj key)
            fn-type $ Fn (Map String JsonValue) String $ -> (Result Number String)
            match (.get obj key)
              (:none)
                Result :err $ str "|missing number field '" key '
              (:some v)
                match v
                  (:number n) (Result :ok n)
                  _ $ Result :err $ str "|invalid number field '" key '
          :schema $ quote $ Fn (Map String JsonValue) String
            -> $ Result Number String
        'json-req-string $ %{} 'CodeEntry
          :code $ quote $ defn json-req-string (obj key)
            fn-type $ Fn (Map String JsonValue) String $ -> (Result String String)
            match (.get obj key)
              (:none)
                Result :err $ str "|missing string field '" key '
              (:some v)
                match v
                  (:string s) (Result :ok s)
                  _ $ Result :err $ str "|invalid string field '" key '
          :schema $ quote $ Fn (Map String JsonValue) String
            -> $ Result String String
        'normalize-username $ %{} 'CodeEntry
          :code $ quote $ defn normalize-username (raw)
            fn-type $ Fn String $ -> (Result String String)
            let
                trimmed $ .trim raw "| "
                n $ .len trimmed
              cond
                  < n 2
                  Result :err "|username must be at least 2 characters"
                (> n 32) (Result :err "|username must be at most 32 characters")
                (has-whitespace-loop trimmed 0 n) (Result :err "|username cannot contain whitespace")
                true $ Result :ok trimmed
          :schema $ quote $ Fn String
            -> $ Result String String
        'user->public-json $ %{} 'CodeEntry
          :code $ quote $ defn user->public-json (u)
            fn-type $ Fn UserRecord $ -> JsonValue
            JsonValue :object $ {}
              |id $ JsonValue :number $ :id u
              |username $ JsonValue :string $ :username u
              |nickname $ JsonValue :string $ :nickname u
          :schema $ quote $ Fn UserRecord (-> JsonValue)
        'validate-file-name $ %{} 'CodeEntry
          :code $ quote $ defn validate-file-name (raw)
            fn-type $ Fn String $ -> (Result String String)
            let
                trimmed $ .trim raw "| "
              cond
                  .empty? trimmed
                  Result :err "|file_name is required"
                (> (.len trimmed) 256)
                  Result :err "|file_name is too long"
                true $ Result :ok trimmed
          :schema $ quote $ Fn String
            -> $ Result String String
        'validate-password $ %{} 'CodeEntry
          :code $ quote $ defn validate-password (raw)
            fn-type $ Fn String $ -> (Result String String)
            if
              < (.len raw) 8
              Result :err "|password must be at least 8 characters"
              Result :ok raw
          :schema $ quote $ Fn String
            -> $ Result String String
        'validate-public-url $ %{} 'CodeEntry
          :code $ quote $ defn validate-public-url (raw)
            fn-type $ Fn String $ -> (Result String String)
            let
                trimmed $ .trim raw "| "
              if
                or (.starts-with? trimmed |https://) (.starts-with? trimmed |http://)
                Result :ok trimmed
                Result :err "|public_url must start with http:// or https://"
          :schema $ quote $ Fn String
            -> $ Result String String
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.wasi.domain $ :require
          unionid.wire :refer $ UnidValue row-option row-safe-int row-text unid-int unid-record unid-text
    'app.wasi.http $ %{} 'FileEntry
      :defs $ {}
        'app-middlewares $ %{} 'CodeEntry
          :code $ quote $ defn app-middlewares ()
            fn-type $ Fn
              -> $ List $ Fn WebContext
                Fn WebContext (-> HttpResponse) (:features :io)
                -> HttpResponse
                :features :io
              :features :io
            let
                cors-cfg $ CorsConfig :allowed-origins ([] |http://127.0.0.1:8080 |http://localhost:8080 |http://127.0.0.1:3000 |http://localhost:3000 |http://localhost:5173) :allowed-methods ([] |GET |POST |PUT |DELETE |OPTIONS) :allowed-headers ([] |Authorization |Content-Type |X-Request-Id) :exposed-headers ([] |X-Request-Id |ETag) :allow-credentials true :max-age-seconds 600
              [] (cors-middleware cors-cfg) security-headers-middleware
          :schema $ quote $ Fn
            -> $ List $ Fn WebContext
              Fn WebContext (-> HttpResponse) (:features :io)
              -> HttpResponse
              :features :io
            :features :io
        'app-routes $ %{} 'CodeEntry
          :code $ quote $ defn app-routes (cfg backend)
            fn-type $ Fn AppConfig UnidBackend $ -> (List Route)
            let
                auth-mw $ bearer-or-cookie-auth-middleware (:jwt-secret cfg) (:session-key cfg) (:cookie-name cfg)
                public-routes $ []
                  Route :method (HttpMethod :get) :pattern |/health :handler $ make-health-handler cfg backend
                  calcit.web.router/client-error-route
                  Route :method (HttpMethod :post) :pattern |/api/auth/register :handler $ make-register-handler cfg backend
                  Route :method (HttpMethod :post) :pattern |/api/auth/login :handler $ make-login-handler cfg backend
                  Route :method (HttpMethod :post) :pattern |/api/auth/qr-exchange :handler $ make-qr-exchange-handler cfg backend
                  Route :method (HttpMethod :post) :pattern |/api/auth/logout :handler $ make-logout-handler cfg
                authed-routes $ wrap-routes ([] auth-mw)
                  []
                    Route :method (HttpMethod :get) :pattern |/api/auth/me :handler $ make-me-handler backend
                    Route :method (HttpMethod :post) :pattern |/api/auth/qr-token :handler $ make-qr-token-handler cfg
                    Route :method (HttpMethod :get) :pattern |/api/files :handler $ make-list-files-handler cfg backend
                    Route :method (HttpMethod :post) :pattern |/api/files :handler $ make-create-file-handler cfg backend
                    Route :method (HttpMethod :delete) :pattern |/api/files/:id :handler $ make-delete-file-handler backend
                    Route :method (HttpMethod :post) :pattern |/api/uploads/presign :handler $ make-presign-handler cfg
              .concat public-routes authed-routes
          :schema $ quote $ Fn AppConfig UnidBackend
            -> $ List Route
          :tests $ []
            %{} 'TestEntry (:name |invite-code-and-cos-presign-guards)
              :code $ quote $ let
                  cfg-no-cos $ .unwrap $ app.wasi.config/build-app-config (Some |dev) None None None (Some |top-secret-invite) None
                  cos-cfg $ app.wasi.config/CosConfig :secret-id |AKIDdemo :secret-key |SecretKeyDemo :bucket |files-1250000000 :region |ap-shanghai :public-base-url |https://cos-sh.tiye.me :prefix |file-paste/
                  cfg-with-cos $ .unwrap $ app.wasi.config/build-app-config (Some |dev) None None None (Some |top-secret-invite) (Some cos-cfg)
                  now-ms $ app.wasi.http/now-epoch-ms
                  p-alice $ calcit.web.auth/AuthPrincipal :subject |alice :roles ([] |user) :issued-at-ms now-ms :expires-at-ms (+ now-ms 60000) :session-id |s-a
                  tok-a $ .unwrap $ calcit.web.auth/sign-jwt-hs256 (:jwt-secret cfg-no-cos) p-alice
                  store $ unionid.mock/empty-mock-store
                  json-hdrs $ [] $ calcit.web.http/make-header |content-type |application/json
                  bad-reg-body $ HttpBody :text $ .to-json
                    JsonValue :object $ {}
                      |username $ JsonValue :string |alice
                      |password $ JsonValue :string |password123
                      |invite_code $ JsonValue :string |wrong-code
                  bad-reg-req $ HttpRequest :method (HttpMethod :post) :path |/api/auth/register :headers json-hdrs :body bad-reg-body
                  bad-reg-resp $ .unwrap $ app.wasi.http/handle-request-with-backend cfg-no-cos (unionid.client/mock-backend store) bad-reg-req
                  health-req $ HttpRequest :method (HttpMethod :get) :path |/health :headers ([]) :body $ HttpBody :empty
                  health-resp $ .unwrap $ app.wasi.http/handle-request-with-backend cfg-no-cos (unionid.client/mock-backend store) health-req
                  auth-hdrs $ [] (calcit.web.http/make-header |content-type |application/json)
                    calcit.web.http/make-header |authorization $ str "|Bearer " tok-a
                  presign-body $ HttpBody :text $ .to-json
                    JsonValue :object $ {}
                      |file_name $ JsonValue :string |paste.png
                      |mime_type $ JsonValue :string |image/png
                      |file_size $ JsonValue :number 4096
                  presign-req $ HttpRequest :method (HttpMethod :post) :path |/api/uploads/presign :headers auth-hdrs :body presign-body
                  presign-503 $ .unwrap $ app.wasi.http/handle-request-with-backend cfg-no-cos (unionid.client/mock-backend store) presign-req
                  presign-200 $ .unwrap $ app.wasi.http/handle-request-with-backend cfg-with-cos (unionid.client/mock-backend store) presign-req
                assert= (assert-type 403 UInt16) (:status bad-reg-resp)
                assert= (assert-type 200 UInt16) (:status health-resp)
                assert= (assert-type 503 UInt16) (:status presign-503)
                assert= (assert-type 200 UInt16) (:status presign-200)
              :tags $ #{} :io
            %{} 'TestEntry (:name |strict-two-user-file-isolation)
              :code $ quote $ let
                  cfg $ .unwrap $ app.wasi.config/build-app-config (Some |dev) None None None (Some |invite-123) None
                  now-ms $ app.wasi.http/now-epoch-ms
                  p-alice $ calcit.web.auth/AuthPrincipal :subject |alice :roles ([] |user) :issued-at-ms now-ms :expires-at-ms (+ now-ms 60000) :session-id |s-a
                  p-bob $ calcit.web.auth/AuthPrincipal :subject |bob :roles ([] |user) :issued-at-ms now-ms :expires-at-ms (+ now-ms 60000) :session-id |s-b
                  tok-a $ .unwrap $ calcit.web.auth/sign-jwt-hs256 (:jwt-secret cfg) p-alice
                  tok-b $ .unwrap $ calcit.web.auth/sign-jwt-hs256 (:jwt-secret cfg) p-bob
                  alice-file-row $ {}
                    |id $ unionid.wire/unid-int 10
                    |owner_username $ unionid.wire/unid-text |alice
                    |file_name $ unionid.wire/unid-text |secret.png
                    |mime_type $ unionid.wire/unid-text |image/png
                    |file_size $ unionid.wire/unid-int 2048
                    |public_url $ unionid.wire/unid-text |https://cos-sh.tiye.me/file-paste/alice/secret.png
                    |object_key $ unionid.wire/unid-text |file-paste/alice/secret.png
                    |note $ unionid.wire/unid-text |alice-private
                    |created_at_ms $ unionid.wire/unid-int now-ms
                  alice-store $ -> (unionid.mock/empty-mock-store)
                    unionid.mock/with-mock-rows "|from files\nfilter owner_username == $owner\nsort -created_at_ms" ([]) ([] alice-file-row)
                  bob-empty-store $ -> (unionid.mock/empty-mock-store)
                    unionid.mock/with-mock-rows "|from files\nfilter owner_username == $owner\nsort -created_at_ms" ([]) ([])
                    unionid.mock/with-mock-rows "|delete files\nfilter id == $id && owner_username == $owner\nreturning" ([]) ([])
                  run-req! $ fn (store method path tok body-opt)
                    fn-type $ Fn unionid.mock/UnidMockStore HttpMethod String String (Option String) (-> HttpResponse) (:features :io)
                    let
                        hdrs $ [] (calcit.web.http/make-header |content-type |application/json)
                          calcit.web.http/make-header |authorization $ str "|Bearer " tok
                        body $ match body-opt
                          (:none) (HttpBody :empty)
                          (:some s) (HttpBody :text s)
                        req $ HttpRequest :method method :path path :headers hdrs :body body
                      .unwrap $ app.wasi.http/handle-request-with-backend cfg (unionid.client/mock-backend store) req
                  body-text $ fn (resp)
                    fn-type $ Fn HttpResponse $ -> String
                    match (:body resp)
                      (:text s) s
                      _ |
                  a-list-resp $ run-req! alice-store (HttpMethod :get) |/api/files tok-a None
                  a-obj $ .unwrap $ app.wasi.domain/expect-json-object
                    .unwrap $ json:parse $ body-text a-list-resp
                  a-files $ .unwrap $ app.wasi.domain/json-req-array a-obj |files
                  b-list-resp $ run-req! bob-empty-store (HttpMethod :get) |/api/files tok-b None
                  b-obj $ .unwrap $ app.wasi.domain/expect-json-object
                    .unwrap $ json:parse $ body-text b-list-resp
                  b-files $ .unwrap $ app.wasi.domain/json-req-array b-obj |files
                  b-del-a $ run-req! bob-empty-store (HttpMethod :delete) |/api/files/10 tok-b None
                assert= (assert-type 200 UInt16) (:status a-list-resp)
                assert= 1 $ .len a-files
                assert= (assert-type 200 UInt16) (:status b-list-resp)
                assert= 0 $ .len b-files
                assert= (assert-type 404 UInt16) (:status b-del-a)
              :tags $ #{} :io
            %{} 'TestEntry (:name |cos-signed-get-urls-on-list-and-create)
              :code $ quote $ let
                  cos-default $ .unwrap $ app.wasi.config/build-cos-config (Some |AKIDdemo) (Some |SecretKeyDemo) (Some |tiye-cn-1306748783) (Some |ap-shanghai) None None
                  cfg $ .unwrap $ app.wasi.config/build-app-config (Some |dev) None None None None (Some cos-default)
                  now-ms $ app.wasi.http/now-epoch-ms
                  p-alice $ calcit.web.auth/AuthPrincipal :subject |alice :roles ([] |user) :issued-at-ms now-ms :expires-at-ms (+ now-ms 60000) :session-id |s-cos
                  tok-a $ .unwrap $ calcit.web.auth/sign-jwt-hs256 (:jwt-secret cfg) p-alice
                  file-row $ {}
                    |id $ unionid.wire/unid-int 42
                    |owner_username $ unionid.wire/unid-text |alice
                    |file_name $ unionid.wire/unid-text |shot.png
                    |mime_type $ unionid.wire/unid-text |image/png
                    |file_size $ unionid.wire/unid-int 4096
                    |public_url $ unionid.wire/unid-text |https://tiye-cn-1306748783.cos.ap-shanghai.myqcloud.com/file-paste/alice/shot.png
                    |object_key $ unionid.wire/unid-text |file-paste/alice/shot.png
                    |note $ unionid.wire/unid-text |private
                    |created_at_ms $ unionid.wire/unid-int now-ms
                  store $ -> (unionid.mock/empty-mock-store)
                    unionid.mock/with-mock-rows "|from files\nfilter owner_username == $owner\nsort -created_at_ms" ([]) ([] file-row)
                    unionid.mock/with-mock-rows "|from files\naggregate { max_id = max id }" ([]) ([])
                    unionid.mock/with-mock-rows "|insert files $row\nreturning" ([]) ([] file-row)
                  hdrs $ [] (calcit.web.http/make-header |content-type |application/json)
                    calcit.web.http/make-header |authorization $ str "|Bearer " tok-a
                  list-req $ HttpRequest :method (HttpMethod :get) :path |/api/files :headers hdrs :body $ HttpBody :empty
                  list-resp $ .unwrap $ app.wasi.http/handle-request-with-backend cfg (unionid.client/mock-backend store) list-req
                  list-text $ match (:body list-resp)
                    (:text s) s
                    _ |
                  list-obj $ .unwrap $ app.wasi.domain/expect-json-object
                    .unwrap $ json:parse list-text
                  list-files $ .unwrap $ app.wasi.domain/json-req-array list-obj |files
                  first-file $ .unwrap $ app.wasi.domain/expect-json-object
                    .unwrap $ .first list-files
                  list-url $ .unwrap $ app.wasi.domain/json-req-string first-file |public_url
                  create-body $ HttpBody :text $ .to-json
                    JsonValue :object $ {}
                      |file_name $ JsonValue :string |shot.png
                      |mime_type $ JsonValue :string |image/png
                      |file_size $ JsonValue :number 4096
                      |public_url $ JsonValue :string |https://tiye-cn-1306748783.cos.ap-shanghai.myqcloud.com/file-paste/alice/shot.png
                      |object_key $ JsonValue :string |file-paste/alice/shot.png
                      |note $ JsonValue :string |private
                  create-req $ HttpRequest :method (HttpMethod :post) :path |/api/files :headers hdrs :body create-body
                  create-resp $ .unwrap $ app.wasi.http/handle-request-with-backend cfg (unionid.client/mock-backend store) create-req
                  create-text $ match (:body create-resp)
                    (:text s) s
                    _ |
                  create-obj $ .unwrap $ app.wasi.domain/expect-json-object
                    .unwrap $ json:parse create-text
                  created-file $ .unwrap $ app.wasi.domain/expect-json-object
                    .unwrap $ .get create-obj |file
                  create-url $ .unwrap $ app.wasi.domain/json-req-string created-file |public_url
                assert= (assert-type 200 UInt16) (:status list-resp)
                assert= true $ .starts-with? list-url |https://tiye-cn-1306748783.cos.ap-shanghai.myqcloud.com/file-paste/alice/shot.png?q-sign-algorithm=sha1&q-ak=AKIDdemo&
                assert= (assert-type 201 UInt16) (:status create-resp)
                assert= true $ .starts-with? create-url |https://tiye-cn-1306748783.cos.ap-shanghai.myqcloud.com/file-paste/alice/shot.png?q-sign-algorithm=sha1&q-ak=AKIDdemo&
              :tags $ #{} :io
            %{} 'TestEntry (:name |qr-login-issue-exchange-and-invalid-401)
              :code $ quote $ let
                  cfg $ .unwrap $ app.wasi.config/build-app-config (Some |dev) None None None (Some |invite-123) None
                  now-ms $ app.wasi.http/now-epoch-ms
                  p-alice $ calcit.web.auth/AuthPrincipal :subject |alice :roles ([] |user) :issued-at-ms now-ms :expires-at-ms (+ now-ms 60000) :session-id |s-qr
                  tok-a $ .unwrap $ calcit.web.auth/sign-jwt-hs256 (:jwt-secret cfg) p-alice
                  user-row $ {}
                    |id $ unionid.wire/unid-int 1
                    |username $ unionid.wire/unid-text |alice
                    |nickname $ unionid.wire/unid-text |Alice
                    |password_hash $ unionid.wire/unid-text |phc-dummy
                    |created_at_ms $ unionid.wire/unid-int now-ms
                  store $ unionid.mock/with-mock-rows (unionid.mock/empty-mock-store) "|from users\nfilter username == $username\ntake 1" ([]) ([] user-row)
                  auth-hdrs $ [] (calcit.web.http/make-header |content-type |application/json)
                    calcit.web.http/make-header |authorization $ str "|Bearer " tok-a
                  json-hdrs $ [] $ calcit.web.http/make-header |content-type |application/json
                  body-text $ fn (resp)
                    fn-type $ Fn HttpResponse $ -> String
                    match (:body resp)
                      (:text s) s
                      _ |
                  issue-req $ HttpRequest :method (HttpMethod :post) :path |/api/auth/qr-token :headers auth-hdrs :body $ HttpBody :empty
                  issue-resp $ .unwrap $ app.wasi.http/handle-request-with-backend cfg (unionid.client/mock-backend store) issue-req
                  issue-obj $ .unwrap $ app.wasi.domain/expect-json-object
                    .unwrap $ json:parse $ body-text issue-resp
                  qr-tok $ .unwrap $ app.wasi.domain/json-req-string issue-obj |token
                  ttl-sec $ .unwrap $ app.wasi.domain/json-req-number issue-obj |expires_in_seconds
                  ex-body $ HttpBody :text $ .to-json
                    JsonValue :object $ {} $ |token (JsonValue :string qr-tok)
                  ex-req $ HttpRequest :method (HttpMethod :post) :path |/api/auth/qr-exchange :headers json-hdrs :body ex-body
                  ex-resp $ .unwrap $ app.wasi.http/handle-request-with-backend cfg (unionid.client/mock-backend store) ex-req
                  ex-obj $ .unwrap $ app.wasi.domain/expect-json-object
                    .unwrap $ json:parse $ body-text ex-resp
                  ex-user $ .unwrap $ app.wasi.domain/expect-json-object
                    .unwrap $ .get ex-obj |user
                  ex-username $ .unwrap $ app.wasi.domain/json-req-string ex-user |username
                  ex-jwt $ .unwrap $ app.wasi.domain/json-req-string ex-obj |token
                  bad-body $ HttpBody :text $ .to-json
                    JsonValue :object $ {} $ |token (JsonValue :string |invalid.token)
                  bad-req $ HttpRequest :method (HttpMethod :post) :path |/api/auth/qr-exchange :headers json-hdrs :body bad-body
                  bad-resp $ .unwrap $ app.wasi.http/handle-request-with-backend cfg (unionid.client/mock-backend store) bad-req
                assert= (assert-type 200 UInt16) (:status issue-resp)
                assert= false $ .empty? qr-tok
                assert= 120 ttl-sec
                assert= (assert-type 200 UInt16) (:status ex-resp)
                assert= |alice ex-username
                assert= false $ .empty? ex-jwt
                assert= (assert-type 401 UInt16) (:status bad-resp)
              :tags $ #{} :io
        'handle-request $ %{} 'CodeEntry
          :code $ quote $ defn handle-request (req)
            fn-type $ Fn HttpRequest
              -> $ Result HttpResponse String
              :features :env :io
            match (load-app-config)
              (:err msg)
                Result :ok $ error-response $ internal-error msg
              (:ok cfg)
                handle-request-with-backend cfg (file-paste-wasi-backend cfg) req
          :schema $ quote $ Fn HttpRequest
            -> $ Result HttpResponse String
            :features :env :io
        'handle-request-with-backend $ %{} 'CodeEntry
          :code $ quote $ defn handle-request-with-backend (cfg backend req)
            fn-type $ Fn AppConfig UnidBackend HttpRequest
              -> $ Result HttpResponse String
              :features :io
            serve-http (app-middlewares) (app-routes cfg backend) req
          :schema $ quote $ Fn AppConfig UnidBackend HttpRequest
            -> $ Result HttpResponse String
            :features :io
        'issue-auth-response $ %{} 'CodeEntry
          :code $ quote $ defn issue-auth-response (cfg ctx status user)
            fn-type $ Fn AppConfig WebContext UInt16 UserRecord
              -> $ Result HttpResponse ApiError
              :features :io
            let
                now-ms $ now-epoch-ms
                principal $ AuthPrincipal :subject (:username user) :roles ([] |user) :issued-at-ms now-ms :expires-at-ms (+ now-ms 2592000000) :session-id $ :request-id ctx
              let?
                  jwt $ map-err->api-error
                    sign-jwt-hs256 (:jwt-secret cfg) principal
                    fn (msg)
                      fn-type $ Fn String $ -> ApiError
                      internal-error $ str "|JWT signing error: " msg
                  sealed-sid $ map-err->api-error
                    seal-session (:session-key cfg) (:cookie-name cfg) principal
                    fn (msg)
                      fn-type $ Fn String $ -> ApiError
                      internal-error $ str "|session seal error: " msg
                let
                    cookie-hdr $ set-cookie-header (:cookie-name cfg) sealed-sid $ session-cookie-spec cfg
                    payload $ JsonValue :object $ {}
                      |ok $ JsonValue :bool true
                      |token $ JsonValue :string jwt
                      |user $ user->public-json user
                  Result :ok $ with-header (json-response status payload) (:name cookie-hdr) (:value cookie-hdr)
          :schema $ quote $ Fn AppConfig WebContext UInt16 UserRecord
            -> $ Result HttpResponse ApiError
            :features :io
        'make-create-file-handler $ %{} 'CodeEntry
          :code $ quote $ defn make-create-file-handler (cfg backend)
            fn-type $ Fn AppConfig UnidBackend $ ->
              Fn WebContext (-> HttpResponse) (:features :io)
            authed-handler $ fn (ctx principal)
              fn-type $ Fn WebContext AuthPrincipal
                -> $ Result HttpResponse ApiError
                :features :io
              let?
                  doc $ read-json-body (:request ctx) 32768
                  obj $ require-json-object doc
                  raw-name $ json-req-str obj |file_name
                  file-name $ or-bad-request $ validate-file-name raw-name
                  mime-type $ json-opt-str obj |mime_type |application/octet-stream
                  file-size $ json-req-int obj |file_size
                  raw-url $ json-req-str obj |public_url
                  public-url $ or-bad-request $ validate-public-url raw-url
                  object-key $ json-req-str obj |object_key
                  note $ json-opt-str obj |note |
                  saved $ unid-res (:request-id ctx)
                    db-create-file backend (:request-id ctx) (:subject principal) file-name mime-type file-size public-url object-key note $ now-epoch-ms
                let
                    now-sec $ floor $ &/ (now-epoch-ms) 1000
                    resolved $ resolve-file-url cfg saved now-sec
                  Result :ok $ created-json $ JsonValue :object
                    {}
                      |ok $ JsonValue :bool true
                      |file $ file->json resolved
          :schema $ quote $ Fn AppConfig UnidBackend
            -> $ Fn WebContext (-> HttpResponse) (:features :io)
        'make-delete-file-handler $ %{} 'CodeEntry
          :code $ quote $ defn make-delete-file-handler (backend)
            fn-type $ Fn UnidBackend $ ->
              Fn WebContext (-> HttpResponse) (:features :io)
            authed-handler $ fn (ctx principal)
              fn-type $ Fn WebContext AuthPrincipal
                -> $ Result HttpResponse ApiError
                :features :io
              let?
                  id $ or-bad-request $ parse-route-id ctx
                  deleted? $ unid-res (:request-id ctx)
                    db-delete-file backend (:request-id ctx) id $ :subject principal
                if deleted?
                  Result :ok $ ok-json $ JsonValue :object
                    {}
                      |ok $ JsonValue :bool true
                      |deleted_id $ JsonValue :number id
                  Result :err $ not-found "|file not found"
          :schema $ quote $ Fn UnidBackend
            -> $ Fn WebContext (-> HttpResponse) (:features :io)
        'make-health-handler $ %{} 'CodeEntry
          :code $ quote $ defn make-health-handler (cfg backend)
            fn-type $ Fn AppConfig UnidBackend $ ->
              Fn WebContext (-> HttpResponse) (:features :io)
            result-handler $ fn (ctx)
              fn-type $ Fn WebContext
                -> $ Result HttpResponse ApiError
                :features :io
              let?
                  st $ unid-res (:request-id ctx) (db-health backend)
                let
                    cos-ready? $ match (:cos cfg)
                      (:some _) true
                      (:none) false
                  Result :ok $ ok-json $ JsonValue :object
                    {}
                      |ok $ JsonValue :bool $ :ok st
                      |service $ JsonValue :string |file-paste
                      |cos_configured $ JsonValue :bool cos-ready?
                      |db $ JsonValue :object $ {}
                        |ok $ JsonValue :bool $ :ok st
                        |read_only $ JsonValue :bool $ :read-only st
          :schema $ quote $ Fn AppConfig UnidBackend
            -> $ Fn WebContext (-> HttpResponse) (:features :io)
        'make-list-files-handler $ %{} 'CodeEntry
          :code $ quote $ defn make-list-files-handler (cfg backend)
            fn-type $ Fn AppConfig UnidBackend $ ->
              Fn WebContext (-> HttpResponse) (:features :io)
            authed-handler $ fn (ctx principal)
              fn-type $ Fn WebContext AuthPrincipal
                -> $ Result HttpResponse ApiError
                :features :io
              let?
                  files $ unid-res (:request-id ctx)
                    db-list-files backend (:request-id ctx) (:subject principal)
                let
                    now-sec $ floor $ &/ (now-epoch-ms) 1000
                    encoded $ .map files $ fn (item)
                      fn-type $ Fn FileItemRecord $ -> JsonValue
                      file->json $ resolve-file-url cfg item now-sec
                  Result :ok $ ok-json $ JsonValue :object
                    {}
                      |ok $ JsonValue :bool true
                      |files $ JsonValue :array encoded
          :schema $ quote $ Fn AppConfig UnidBackend
            -> $ Fn WebContext (-> HttpResponse) (:features :io)
        'make-login-handler $ %{} 'CodeEntry
          :code $ quote $ defn make-login-handler (cfg backend)
            fn-type $ Fn AppConfig UnidBackend $ ->
              Fn WebContext (-> HttpResponse) (:features :io)
            result-handler $ fn (ctx)
              fn-type $ Fn WebContext
                -> $ Result HttpResponse ApiError
                :features :io
              let?
                  doc $ read-json-body (:request ctx) 16384
                  obj $ require-json-object doc
                  raw-username $ json-req-str obj |username
                  username $ or-bad-request $ normalize-username raw-username
                  password $ json-req-str obj |password
                  user-opt $ unid-res (:request-id ctx)
                    db-find-user-by-username backend (:request-id ctx) username
                  user $ option-or-err user-opt $ unauthorized "|invalid username or password"
                  verified? $ map-err->api-error
                    verify-password password $ :password-hash user
                    fn (msg)
                      fn-type $ Fn String $ -> ApiError
                      internal-error $ str "|Argon2id verify error: " msg
                if verified?
                  issue-auth-response cfg ctx (assert-type 200 UInt16) user
                  Result :err $ unauthorized "|invalid username or password"
          :schema $ quote $ Fn AppConfig UnidBackend
            -> $ Fn WebContext (-> HttpResponse) (:features :io)
        'make-logout-handler $ %{} 'CodeEntry
          :code $ quote $ defn make-logout-handler (cfg)
            fn-type $ Fn AppConfig $ ->
              Fn WebContext (-> HttpResponse) (:features :io)
            result-handler $ fn (_ctx)
              fn-type $ Fn WebContext
                -> $ Result HttpResponse ApiError
                :features :io
              let
                  hdr $ clear-cookie-header (:cookie-name cfg) (session-cookie-spec cfg)
                  payload $ JsonValue :object $ {}
                    |ok $ JsonValue :bool true
                Result :ok $ with-header (ok-json payload) (:name hdr) (:value hdr)
          :schema $ quote $ Fn AppConfig
            -> $ Fn WebContext (-> HttpResponse) (:features :io)
        'make-me-handler $ %{} 'CodeEntry
          :code $ quote $ defn make-me-handler (backend)
            fn-type $ Fn UnidBackend $ ->
              Fn WebContext (-> HttpResponse) (:features :io)
            authed-handler $ fn (ctx principal)
              fn-type $ Fn WebContext AuthPrincipal
                -> $ Result HttpResponse ApiError
                :features :io
              let?
                  user-opt $ unid-res (:request-id ctx)
                    db-find-user-by-username backend (:request-id ctx) (:subject principal)
                  user $ option-or-err user-opt $ unauthorized "|user not found"
                Result :ok $ ok-json $ JsonValue :object
                  {}
                    |ok $ JsonValue :bool true
                    |user $ user->public-json user
          :schema $ quote $ Fn UnidBackend
            -> $ Fn WebContext (-> HttpResponse) (:features :io)
        'make-presign-handler $ %{} 'CodeEntry
          :code $ quote $ defn make-presign-handler (cfg)
            fn-type $ Fn AppConfig $ ->
              Fn WebContext (-> HttpResponse) (:features :io)
            authed-handler $ fn (ctx principal)
              fn-type $ Fn WebContext AuthPrincipal
                -> $ Result HttpResponse ApiError
                :features :io
              match (:cos cfg)
                (:none)
                  Result :err $ service-unavailable-cos
                (:some cos-cfg)
                  let?
                      doc $ read-json-body (:request ctx) 16384
                      obj $ require-json-object doc
                      raw-name $ json-req-str obj |file_name
                      file-name $ or-bad-request $ validate-file-name raw-name
                      mime-type $ json-opt-str obj |mime_type |application/octet-stream
                      _size $ json-opt-int obj |file_size 0
                    let
                        now-ms $ now-epoch-ms
                        rand-token $ .slice (uuid-v7!) 0 $ Some 8
                        signed $ build-presigned-put cos-cfg (:subject principal) file-name mime-type now-ms rand-token
                      Result :ok $ ok-json $ JsonValue :object
                        {}
                          |ok $ JsonValue :bool true
                          |upload_url $ JsonValue :string $ :upload-url signed
                          |public_url $ JsonValue :string $ :public-url signed
                          |object_key $ JsonValue :string $ :object-key signed
                          |content_type $ JsonValue :string $ :content-type signed
          :schema $ quote $ Fn AppConfig
            -> $ Fn WebContext (-> HttpResponse) (:features :io)
        'make-qr-exchange-handler $ %{} 'CodeEntry
          :code $ quote $ defn make-qr-exchange-handler (cfg backend)
            fn-type $ Fn AppConfig UnidBackend $ ->
              Fn WebContext (-> HttpResponse) (:features :io)
            result-handler $ fn (ctx)
              fn-type $ Fn WebContext
                -> $ Result HttpResponse ApiError
                :features :io
              let?
                  doc $ read-json-body (:request ctx) 16384
                  obj $ require-json-object doc
                  token $ json-req-str obj |token
                  username $ map-err->api-error
                    verify-qr-login-token (:session-key cfg) token $ now-epoch-ms
                    fn (msg)
                      fn-type $ Fn String $ -> ApiError
                      unauthorized $ str "|invalid or expired QR login token: " msg
                  user-opt $ unid-res (:request-id ctx)
                    db-find-user-by-username backend (:request-id ctx) username
                  user $ option-or-err user-opt $ unauthorized "|user not found"
                issue-auth-response cfg ctx (assert-type 200 UInt16) user
          :schema $ quote $ Fn AppConfig UnidBackend
            -> $ Fn WebContext (-> HttpResponse) (:features :io)
        'make-qr-token-handler $ %{} 'CodeEntry
          :code $ quote $ defn make-qr-token-handler (cfg)
            fn-type $ Fn AppConfig $ ->
              Fn WebContext (-> HttpResponse) (:features :io)
            authed-handler $ fn (ctx principal)
              fn-type $ Fn WebContext AuthPrincipal
                -> $ Result HttpResponse ApiError
                :features :io
              let
                  now-ms $ now-epoch-ms
                  ttl-ms 120000
                let?
                    token $ map-err->api-error
                      issue-qr-login-token (:session-key cfg) (:subject principal) now-ms ttl-ms
                      fn (msg)
                        fn-type $ Fn String $ -> ApiError
                        internal-error $ str "|QR login token error: " msg
                  Result :ok $ ok-json $ JsonValue :object
                    {}
                      |ok $ JsonValue :bool true
                      |token $ JsonValue :string token
                      |expires_in_seconds $ JsonValue :number 120
          :schema $ quote $ Fn AppConfig
            -> $ Fn WebContext (-> HttpResponse) (:features :io)
        'make-register-handler $ %{} 'CodeEntry
          :code $ quote $ defn make-register-handler (cfg backend)
            fn-type $ Fn AppConfig UnidBackend $ ->
              Fn WebContext (-> HttpResponse) (:features :io)
            result-handler $ fn (ctx)
              fn-type $ Fn WebContext
                -> $ Result HttpResponse ApiError
                :features :io
              let?
                  expected-invite $ option-or-err (:invite-code cfg)
                    forbidden "|registration is closed: APP_INVITE_CODE is not configured"
                  doc $ read-json-body (:request ctx) 16384
                  obj $ require-json-object doc
                  provided-invite $ map-err->api-error (json-req-str obj |invite_code)
                    fn (_)
                      fn-type $ Fn ApiError $ -> ApiError
                      forbidden "|invite_code is required"
                  _ $ if (verify-shared-secret expected-invite provided-invite) (Result :ok &unit)
                    Result :err $ forbidden "|invalid invite_code"
                  raw-username $ json-req-str obj |username
                  username $ or-bad-request $ normalize-username raw-username
                  raw-password $ json-req-str obj |password
                  password $ or-bad-request $ validate-password raw-password
                  raw-nick-str $ json-opt-str obj |nickname |
                let
                    raw-nick $ .trim raw-nick-str "| "
                    nickname $ if (.empty? raw-nick) username raw-nick
                  let?
                      phc $ map-err->api-error (hash-password password)
                        fn (msg)
                          fn-type $ Fn String $ -> ApiError
                          internal-error $ str "|Argon2id error: " msg
                      saved-user $ unid-res (:request-id ctx)
                        db-insert-user backend (:request-id ctx) username nickname phc $ now-epoch-ms
                    issue-auth-response cfg ctx (assert-type 201 UInt16) saved-user
          :schema $ quote $ Fn AppConfig UnidBackend
            -> $ Fn WebContext (-> HttpResponse) (:features :io)
        'now-epoch-ms $ %{} 'CodeEntry
          :code $ quote $ defn now-epoch-ms ()
            fn-type $ Fn (-> Number) (:features :io)
            floor $ unix-time-ms
          :schema $ quote $ Fn (-> Number) (:features :io)
        'parse-route-id $ %{} 'CodeEntry
          :code $ quote $ defn parse-route-id (ctx)
            fn-type $ Fn WebContext $ -> (Result Number String)
            match (route-param ctx |id)
              (:none) (Result :err "|missing ':id' route parameter")
              (:some raw-id)
                match (parse-strict-int raw-id)
                  (:err msg)
                    Result :err $ str "|invalid id: " msg
                  (:ok n)
                    if (< n 1) (Result :err "|id must be a positive integer") (Result :ok n)
          :schema $ quote $ Fn WebContext
            -> $ Result Number String
        'reload! $ %{} 'CodeEntry
          :code $ quote $ defn reload! ()
            fn-type $ Fn $ -> Unit
            , &unit
          :schema $ quote $ Fn (-> Unit)
        'resolve-file-url $ %{} 'CodeEntry
          :code $ quote $ defn resolve-file-url (cfg item now-sec)
            fn-type $ Fn AppConfig FileItemRecord Number $ -> FileItemRecord
            if
              .empty? $ :object-key item
              , item $ match (:cos cfg)
                (:none) item
                (:some cos-cfg)
                  let
                      default-origin $ str |https:// (:bucket cos-cfg) |.cos. (:region cos-cfg) |.myqcloud.com
                    if
                      = (:public-base-url cos-cfg) default-origin
                      let
                          signed-url $ presign-get-url (:secret-id cos-cfg) (:secret-key cos-cfg) (:bucket cos-cfg) (:region cos-cfg) (:object-key item) now-sec 86400
                        FileItemRecord :id (:id item) :owner-username (:owner-username item) :file-name (:file-name item) :mime-type (:mime-type item) :file-size (:file-size item) :public-url signed-url :object-key (:object-key item) :note (:note item) :created-at-ms $ :created-at-ms item
                      , item
          :schema $ quote $ Fn AppConfig FileItemRecord Number (-> FileItemRecord)
          :tests $ [] $ %{} 'TestEntry (:name |resolve-file-url-presigns-private-cos)
            :code $ quote $ let
                item $ app.wasi.domain/FileItemRecord :id 1 :owner-username |alice :file-name |pic.png :mime-type |image/png :file-size 1024 :public-url |https://tiye-cn-1306748783.cos.ap-shanghai.myqcloud.com/file-paste/alice/pic.png :object-key |file-paste/alice/pic.png :note | :created-at-ms 1700000000000
                cos-default $ .unwrap $ app.wasi.config/build-cos-config (Some |AKIDdemo) (Some |SecretKeyDemo) (Some |tiye-cn-1306748783) (Some |ap-shanghai) None None
                cos-custom $ .unwrap $ app.wasi.config/build-cos-config (Some |AKIDdemo) (Some |SecretKeyDemo) (Some |tiye-cn-1306748783) (Some |ap-shanghai) (Some |https://cos-sh.tiye.me) None
                cfg-default $ .unwrap $ app.wasi.config/build-app-config (Some |dev) None None None None (Some cos-default)
                cfg-custom $ .unwrap $ app.wasi.config/build-app-config (Some |dev) None None None None (Some cos-custom)
                cfg-none $ .unwrap $ app.wasi.config/build-app-config (Some |dev) None None None None None
                r-default $ app.wasi.http/resolve-file-url cfg-default item 1700000000
                r-custom $ app.wasi.http/resolve-file-url cfg-custom item 1700000000
                r-none $ app.wasi.http/resolve-file-url cfg-none item 1700000000
              assert= true $ .starts-with? (:public-url r-default) |https://tiye-cn-1306748783.cos.ap-shanghai.myqcloud.com/file-paste/alice/pic.png?q-sign-algorithm=sha1&q-ak=AKIDdemo&q-sign-time=1700000000;1700086400&q-key-time=1700000000;1700086400&q-header-list=host&q-url-param-list=&q-signature=
              assert= (:public-url item) (:public-url r-custom)
              assert= (:public-url item) (:public-url r-none)
            :tags $ #{} :pure
        'service-unavailable-cos $ %{} 'CodeEntry
          :code $ quote $ defn service-unavailable-cos ()
            fn-type $ Fn $ -> ApiError
            ApiError :status (assert-type 503 UInt16) :code |cos_not_configured :message "|尚未配置腾讯云 COS 密钥，请先填写 /Users/chenyong/services-ja/secrets/cos-upload.env 并执行 ctl sync-cos" :request-id None
          :schema $ quote $ Fn (-> ApiError)
        'session-cookie-spec $ %{} 'CodeEntry
          :code $ quote $ defn session-cookie-spec (cfg)
            fn-type $ Fn AppConfig $ -> CookieSpec
            CookieSpec :path |/ :max-age (Some 2592000) :http-only true :secure
              not $ :dev-mode cfg
              , :same-site $ SameSite :lax
          :schema $ quote $ Fn AppConfig (-> CookieSpec)
        'unid-res $ %{} 'CodeEntry
          :code $ quote $ defn unid-res (req-id res)
            map-err->api-error res $ fn (err)
              fn-type $ Fn UnidError $ -> ApiError
              unid-error->api-error err req-id
          :schema $ quote $ Fn String (Result T UnidError)
            -> $ Result T ApiError
            :generics T
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.wasi.http $ :require
          app.wasi.config :refer $ AppConfig load-app-config
          app.wasi.cos :refer $ build-presigned-put presign-get-url
          app.wasi.db :refer $ db-create-file db-delete-file db-find-user-by-username db-health db-insert-user db-list-files file-paste-wasi-backend unid-error->api-error
          app.wasi.domain :refer $ FileItemRecord UserRecord file->json normalize-username user->public-json validate-file-name validate-password validate-public-url
          calcit.std.uuid :refer $ uuid-v7!
          calcit.web.auth :refer $ AuthPrincipal hash-password issue-qr-login-token seal-session sign-jwt-hs256 verify-password verify-qr-login-token verify-shared-secret
          calcit.web.http :refer $ ApiError CookieSpec SameSite clear-cookie-header created-json error-response forbidden internal-error json-opt-int json-opt-str json-req-int json-req-str json-response map-err->api-error not-found ok-json option-or-err or-bad-request parse-strict-int read-json-body require-json-object set-cookie-header unauthorized with-header
          calcit.web.router :refer $ CorsConfig Route WebContext authed-handler bearer-or-cookie-auth-middleware cors-middleware result-handler route-param security-headers-middleware serve-http wrap-routes
          unionid.client :refer $ UnidBackend
          unionid.protocol :refer $ UnidError
    'app.wasi.web $ %{} 'FileEntry
      :defs $ {}
        '*store $ %{} 'CodeEntry
          :code $ quote $ defref *store (initial-store)
          :schema $ quote $ Ref AppStore
        'bootstrap-session! $ %{} 'CodeEntry
          :code $ quote $ defn bootstrap-session! ()
            fn-type $ Fn (-> Unit) (:features :io :js-ffi :state)
            load-health!
            fetch-me! $ fn (res)
              fn-type $ Fn
                Result (Option AuthUser) String
                -> Unit
                :features :io :js-ffi :state
              match res
                (:err msg)
                  do
                    reset! *store $ -> @*store (.assoc :loading-session? false)
                      .assoc :error-msg $ Some msg
                    render-app!
                (:ok user-opt)
                  match user-opt
                    (:none)
                      do
                        reset! *store $ -> @*store (.assoc :loading-session? false) (.assoc :user None)
                        render-app!
                    (:some u) (on-authenticated! u)
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'dispatch! $ %{} 'CodeEntry
          :code $ quote $ defn dispatch! (op)
            fn-type $ Fn WebOp (-> Unit) (:features :io :js-ffi :state)
            match op
              (:submit-auth) (handle-submit-auth!)
              (:logout) (handle-logout!)
              (:trigger-file-picker) (click-file-input! |#fp-file-input)
              (:copy-text text label) (handle-copy! text label)
              (:delete-file id) (handle-delete-file! id)
              (:refresh-all) (load-user-data!)
              (:show-qr-login) (show-qr-login!)
              (:scan-qr-login) (scan-qr-login!)
              _ $ do
                reset! *store $ apply-draft-op @*store op
                render-app!
          :schema $ quote $ Fn WebOp (-> Unit) (:features :io :js-ffi :state)
        'handle-copy! $ %{} 'CodeEntry
          :code $ quote $ defn handle-copy! (text label)
            fn-type $ Fn String String (-> Unit) (:features :io :js-ffi :state)
            copy-to-clipboard! text $ fn (res)
              fn-type $ Fn (Result Unit String) (-> Unit) (:features :io :js-ffi :state)
              match res
                (:err msg) (set-error! msg)
                (:ok _)
                  do
                    reset! *store $ -> @*store (.assoc :error-msg None)
                      .assoc :ok-msg $ Some label
                    render-app!
          :schema $ quote $ Fn String String (-> Unit) (:features :io :js-ffi :state)
        'handle-delete-file! $ %{} 'CodeEntry
          :code $ quote $ defn handle-delete-file! (id)
            fn-type $ Fn Number (-> Unit) (:features :io :js-ffi :state)
            delete-file! id $ fn (res)
              fn-type $ Fn (Result Unit String) (-> Unit) (:features :io :js-ffi :state)
              match res
                (:err msg) (set-error! msg)
                (:ok _)
                  let
                      remaining $ .filter (:files @*store)
                        fn (item)
                          fn-type $ Fn FileItemRecord $ -> Bool
                          not $ = (:id item) id
                    reset! *store $ -> @*store (.assoc :files remaining)
                      .assoc :ok-msg $ Some "|已删除文件记录"
                    render-app!
          :schema $ quote $ Fn Number (-> Unit) (:features :io :js-ffi :state)
        'handle-logout! $ %{} 'CodeEntry
          :code $ quote $ defn handle-logout! ()
            fn-type $ Fn (-> Unit) (:features :io :js-ffi :state)
            submit-logout! $ fn (res)
              fn-type $ Fn (Result Unit String) (-> Unit) (:features :io :js-ffi :state)
              match res
                (:err msg) (set-error! msg)
                (:ok _)
                  do
                    reset! *store $ -> (initial-store) (.assoc :loading-session? false)
                      .assoc :health $ :health @*store
                    render-app!
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'handle-submit-auth! $ %{} 'CodeEntry
          :code $ quote $ defn handle-submit-auth! ()
            fn-type $ Fn (-> Unit) (:features :io :js-ffi :state)
            let
                st @*store
              reset! *store $ -> st (.assoc :auth-busy? true) (.assoc :error-msg None)
              render-app!
              submit-auth! (:auth-mode st) (:auth-username st) (:auth-password st) (:auth-invite-code st) (:auth-nickname st)
                fn (res)
                  fn-type $ Fn (Result AuthUser String) (-> Unit) (:features :io :js-ffi :state)
                  match res
                    (:err msg)
                      do
                        reset! *store $ -> @*store (.assoc :auth-busy? false)
                          .assoc :error-msg $ Some msg
                        render-app!
                    (:ok u) (on-authenticated! u)
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'handle-upload-file! $ %{} 'CodeEntry
          :code $ quote $ defn handle-upload-file! (file)
            fn-type $ Fn BrowserFile (-> Unit) (:features :io :js-ffi :state)
            let
                st @*store
              match (:user st)
                (:none) &unit
                (:some _)
                  if (:uploading? st) &unit $ let
                      raw-name $ file.:name
                      file-name $ if (.empty? raw-name) |pasted-image.png raw-name
                      raw-mime $ file.:type
                      mime-type $ if (.empty? raw-mime) |application/octet-stream raw-mime
                      file-size $ file.:size
                      note $ :note-draft st
                    reset! *store $ -> st (.assoc :uploading? true) (.assoc :upload-label file-name) (.assoc :error-msg None) (.assoc :ok-msg None)
                    render-app!
                    request-presign! file-name mime-type file-size $ fn (presign-res)
                      fn-type $ Fn (Result PresignInfo String) (-> Unit) (:features :io :js-ffi :state)
                      match presign-res
                        (:err msg)
                          do
                            reset! *store $ -> @*store (.assoc :uploading? false)
                              .assoc :error-msg $ Some msg
                            render-app!
                        (:ok info)
                          put-file-to-cos! (:upload-url info) (:content-type info) file $ fn (put-res)
                            fn-type $ Fn (Result Unit String) (-> Unit) (:features :io :js-ffi :state)
                            match put-res
                              (:err msg)
                                do
                                  reset! *store $ -> @*store (.assoc :uploading? false)
                                    .assoc :error-msg $ Some msg
                                  render-app!
                              (:ok _)
                                create-file-record! file-name (:content-type info) file-size (:public-url info) (:object-key info) note $ fn (save-res)
                                  fn-type $ Fn (Result FileItemRecord String) (-> Unit) (:features :io :js-ffi :state)
                                  match save-res
                                    (:err msg)
                                      do
                                        reset! *store $ -> @*store (.assoc :uploading? false)
                                          .assoc :error-msg $ Some msg
                                        render-app!
                                    (:ok saved)
                                      let
                                          cur @*store
                                          next-files $ .concat ([] saved) (:files cur)
                                        reset! *store $ -> cur (.assoc :uploading? false) (.assoc :files next-files) (.assoc :note-draft |)
                                          .assoc :ok-msg $ Some $ str "|上传成功: " (:file-name saved)
                                        render-app!
          :schema $ quote $ Fn BrowserFile (-> Unit) (:features :io :js-ffi :state)
        'load-health! $ %{} 'CodeEntry
          :code $ quote $ defn load-health! ()
            fn-type $ Fn (-> Unit) (:features :io :js-ffi :state)
            fetch-health! $ fn (res)
              fn-type $ Fn (Result HealthInfo String) (-> Unit) (:features :io :js-ffi :state)
              match res
                (:err _) &unit
                (:ok h)
                  do
                    reset! *store $ .assoc @*store :health $ Some h
                    render-app!
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'load-user-data! $ %{} 'CodeEntry
          :code $ quote $ defn load-user-data! ()
            fn-type $ Fn (-> Unit) (:features :io :js-ffi :state)
            load-health!
            fetch-files! $ fn (res)
              fn-type $ Fn
                Result (List FileItemRecord) String
                -> Unit
                :features :io :js-ffi :state
              match res
                (:err msg) (set-error! msg)
                (:ok files)
                  do
                    reset! *store $ .assoc @*store :files files
                    render-app!
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'main! $ %{} 'CodeEntry
          :code $ quote $ defn main! ()
            fn-type $ Fn (-> Unit) (:features :io :js-ffi :state)
            bind-window-paste! handle-upload-file!
            render-app!
            bootstrap-session!
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'mount-target $ %{} 'CodeEntry
          :code $ quote $ defn mount-target ()
            fn-type $ Fn (-> DomElement) (:features :js-ffi)
            .unwrap $ query-selector |#app
          :schema $ quote $ Fn (-> DomElement) (:features :js-ffi)
        'on-authenticated! $ %{} 'CodeEntry
          :code $ quote $ defn on-authenticated! (user)
            fn-type $ Fn AuthUser (-> Unit) (:features :io :js-ffi :state)
            reset! *store $ -> @*store (.assoc :loading-session? false) (.assoc :auth-busy? false)
              .assoc :user $ Some user
              .assoc :auth-password |
              .assoc :error-msg None
            render-app!
            load-user-data!
          :schema $ quote $ Fn AuthUser (-> Unit) (:features :io :js-ffi :state)
        'reload! $ %{} 'CodeEntry
          :code $ quote $ defn reload! ()
            fn-type $ Fn (-> Unit) (:features :io :js-ffi :state)
            clear-cache!
            render-app!
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'render-app! $ %{} 'CodeEntry
          :code $ quote $ defn render-app! ()
            fn-type $ Fn (-> Unit) (:features :io :js-ffi :state)
            render-with! (mount-target)
              fn () $ comp-app @*store handle-upload-file!
              , dispatch!
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'set-error! $ %{} 'CodeEntry
          :code $ quote $ defn set-error! (msg)
            fn-type $ Fn String (-> Unit) (:features :io :js-ffi :state)
            reset! *store $ -> @*store
              .assoc :error-msg $ Some msg
              .assoc :ok-msg None
            render-app!
          :schema $ quote $ Fn String (-> Unit) (:features :io :js-ffi :state)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.wasi.web $ :require
          app.wasi.domain :refer $ AuthUser FileItemRecord HealthInfo PresignInfo
          app.wasi.web-api :refer $ BrowserFile bind-window-paste! click-file-input! copy-to-clipboard! create-file-record! delete-file! fetch-files! fetch-health! fetch-me! put-file-to-cos! request-presign! scan-qr-login! show-qr-login! submit-auth! submit-logout!
          app.wasi.web-types :refer $ AppStore WebOp apply-draft-op initial-store
          app.wasi.web-ui :refer $ comp-app
          respo.core :refer $ clear-cache! render-with!
          respo.dom :refer $ DomElement
          respo.ffi.browser :refer $ query-selector
    'app.wasi.web-api $ %{} 'FileEntry
      :defs $ {}
        'BrowserClipboard $ %{} 'CodeEntry
          :code $ quote $ deftrait BrowserClipboard
            .write-text! $ Fn app.wasi.web-api/BrowserClipboard String $ -> JsObject
          :ffi $ {} (:backend :js) (:kind :external-object)
            :names $ {} $ :write-text! |writeText
          :schema $ quote Trait
        'BrowserClipboardEvent $ %{} 'CodeEntry
          :code $ quote $ deftrait BrowserClipboardEvent
            :clipboard-data $ JsNullish app.wasi.web-api/BrowserDataTransfer
          :ffi $ {} (:backend :js) (:kind :external-object)
            :names $ {} $ :clipboard-data |clipboardData
          :schema $ quote Trait
        'BrowserDataTransfer $ %{} 'CodeEntry
          :code $ quote $ deftrait BrowserDataTransfer
            :files $ JsNullish app.wasi.web-api/BrowserFileList
          :ffi $ {} (:backend :js) (:kind :external-object)
          :schema $ quote Trait
        'BrowserDragEvent $ %{} 'CodeEntry
          :code $ quote $ deftrait BrowserDragEvent
            :data-transfer $ JsNullish app.wasi.web-api/BrowserDataTransfer
            .prevent-default! $ Fn app.wasi.web-api/BrowserDragEvent $ -> Unit
          :ffi $ {} (:backend :js) (:kind :external-object)
            :names $ {} (:data-transfer |dataTransfer) (:prevent-default! |preventDefault)
          :schema $ quote Trait
        'BrowserFile $ %{} 'CodeEntry
          :code $ quote $ deftrait BrowserFile (:name 'String) (:type 'String) (:size 'Number)
          :ffi $ {} (:backend :js) (:kind :external-object)
          :schema $ quote Trait
        'BrowserFileList $ %{} 'CodeEntry
          :code $ quote $ deftrait BrowserFileList (:length 'Number)
            .item $ Fn app.wasi.web-api/BrowserFileList Number $ -> (JsNullish app.wasi.web-api/BrowserFile)
          :ffi $ {} (:backend :js) (:kind :external-object)
          :schema $ quote Trait
        'BrowserInputEl $ %{} 'CodeEntry
          :code $ quote $ deftrait BrowserInputEl
            :files $ JsNullish app.wasi.web-api/BrowserFileList
            .click! $ Fn app.wasi.web-api/BrowserInputEl $ -> Unit
          :ffi $ {} (:backend :js) (:kind :external-object)
            :names $ {} $ :click! |click
          :schema $ quote Trait
        'BrowserNavigator $ %{} 'CodeEntry
          :code $ quote $ deftrait BrowserNavigator
            :clipboard $ JsNullish app.wasi.web-api/BrowserClipboard
          :ffi $ {} (:backend :js) (:kind :external-object)
          :schema $ quote Trait
        'BrowserWindow $ %{} 'CodeEntry
          :code $ quote $ deftrait BrowserWindow
            .add-event-listener! $ Fn app.wasi.web-api/BrowserWindow String
              Fn app.wasi.web-api/BrowserClipboardEvent (-> Unit) (:features :io :js-ffi :state)
              -> Unit
            .show-qr-login! $ Fn app.wasi.web-api/BrowserWindow (-> Unit) (:features :io :js-ffi)
            .scan-qr-login! $ Fn app.wasi.web-api/BrowserWindow (-> Unit) (:features :io :js-ffi)
          :ffi $ {} (:backend :js) (:kind :external-object)
            :names $ {} (:add-event-listener! |addEventListener) (:scan-qr-login! |__topixScanQrLogin) (:show-qr-login! |__topixShowQrLogin)
          :schema $ quote Trait
        'bind-window-paste! $ %{} 'CodeEntry
          :code $ quote $ defn bind-window-paste! (on-file!)
            fn-type $ Fn
              Fn BrowserFile (-> Unit) (:features :io :js-ffi :state)
              -> Unit
              :features :io :js-ffi :state
            let
                win $ js-cast js/window 'app.wasi.web-api/BrowserWindow
              win .add-event-listener! |paste $ fn (ev)
                fn-type $ Fn BrowserClipboardEvent (-> Unit) (:features :io :js-ffi :state)
                match
                  js-nullish->option $ ev.:clipboard-data
                  (:none) &unit
                  (:some dt)
                    match (extract-first-file dt)
                      (:none) &unit
                      (:some f) (on-file! f)
          :schema $ quote $ Fn
            Fn BrowserFile (-> Unit) (:features :io :js-ffi :state)
            -> Unit
            :features :io :js-ffi :state
        'click-file-input! $ %{} 'CodeEntry
          :code $ quote $ defn click-file-input! (selector)
            fn-type $ Fn String (-> Unit) (:features :js-ffi)
            match (query-selector selector)
              (:none) &unit
              (:some el)
                let
                    inp $ js-cast el 'app.wasi.web-api/BrowserInputEl
                  inp .click!
                  , &unit
          :schema $ quote $ Fn String (-> Unit) (:features :js-ffi)
        'copy-to-clipboard! $ %{} 'CodeEntry
          :code $ quote $ defn copy-to-clipboard! (text on-done!)
            fn-type $ Fn String
              Fn (Result Unit String) (-> Unit) (:features :io :js-ffi :state)
              -> Unit
              :features :io :js-ffi :state
            let
                nav $ js-cast js/navigator 'app.wasi.web-api/BrowserNavigator
              match
                js-nullish->option $ nav.:clipboard
                (:none)
                  on-done! $ Result :err "|当前浏览器不支持剪贴板 API"
                (:some clip)
                  match
                    try-js $ clip .write-text! text
                    (:err err)
                      let
                          js-err $ shared/normalize-error err
                        on-done! $ Result :err $ :message js-err
                    (:ok raw-promise)
                      let
                          p $ js-cast (js/Promise.resolve raw-promise) 'js-ffi.ajax/AjaxPromiseHost
                        p .then-observe!
                          fn (_v)
                            fn-type $ Fn (JsNullish JsObject) (-> Unit) (:features :io :js-ffi :state)
                            on-done! $ Result :ok &unit
                          fn (raw-err)
                            fn-type $ Fn (JsNullish JsObject) (-> Unit) (:features :io :js-ffi :state)
                            let
                                js-err $ shared/normalize-error raw-err
                              on-done! $ Result :err $ :message js-err
                        , &unit
          :schema $ quote $ Fn String
            Fn (Result Unit String) (-> Unit) (:features :io :js-ffi :state)
            -> Unit
            :features :io :js-ffi :state
        'create-file-record! $ %{} 'CodeEntry
          :code $ quote $ defn create-file-record! (file-name mime-type file-size public-url object-key note on-done!)
            fn-type $ Fn String String Number String String String
              Fn (Result FileItemRecord String) (-> Unit) (:features :io :js-ffi :state)
              -> Unit
              :features :io :js-ffi :state
            let
                payload $ JsonValue :object $ {}
                  |file_name $ JsonValue :string file-name
                  |mime_type $ JsonValue :string mime-type
                  |file_size $ JsonValue :number file-size
                  |public_url $ JsonValue :string public-url
                  |object_key $ JsonValue :string object-key
                  |note $ JsonValue :string note
              ajax/post-json! |/api/files payload $ fn (res)
                fn-type $ Fn (Result JsonValue ajax/AjaxError) (-> Unit) (:features :io :js-ffi :state)
                on-done! $ match res
                  (:err err)
                    Result :err $ :message err
                  (:ok doc)
                    let?
                        obj $ expect-json-object doc
                      match (.get obj |file)
                        (:none) (Result :err "|missing file in response")
                        (:some f-doc) (json->file-item f-doc)
          :schema $ quote $ Fn String String Number String String String
            Fn (Result FileItemRecord String) (-> Unit) (:features :io :js-ffi :state)
            -> Unit
            :features :io :js-ffi :state
        'delete-file! $ %{} 'CodeEntry
          :code $ quote $ defn delete-file! (id on-done!)
            fn-type $ Fn Number
              Fn (Result Unit String) (-> Unit) (:features :io :js-ffi :state)
              -> Unit
              :features :io :js-ffi :state
            ajax/delete-json! (str |/api/files/ id)
              fn (res)
                fn-type $ Fn (Result JsonValue ajax/AjaxError) (-> Unit) (:features :io :js-ffi :state)
                on-done! $ match res
                  (:err err)
                    Result :err $ :message err
                  (:ok _) (Result :ok &unit)
          :schema $ quote $ Fn Number
            Fn (Result Unit String) (-> Unit) (:features :io :js-ffi :state)
            -> Unit
            :features :io :js-ffi :state
        'extract-file-from-input-target $ %{} 'CodeEntry
          :code $ quote $ defn extract-file-from-input-target (raw-target)
            fn-type $ Fn DomElement
              -> $ Option BrowserFile
              :features :js-ffi
            let
                inp $ js-cast raw-target 'app.wasi.web-api/BrowserInputEl
              match
                js-nullish->option $ inp.:files
                (:none) None
                (:some flist)
                  if
                    > (flist.:length) 0
                    js-nullish->option $ flist .item 0
                    , None
          :schema $ quote $ Fn DomElement
            -> $ Option BrowserFile
            :features :js-ffi
        'extract-first-file $ %{} 'CodeEntry
          :code $ quote $ defn extract-first-file (dt)
            fn-type $ Fn BrowserDataTransfer
              -> $ Option BrowserFile
              :features :js-ffi
            match
              js-nullish->option $ dt.:files
              (:none) None
              (:some flist)
                if
                  > (flist.:length) 0
                  js-nullish->option $ flist .item 0
                  , None
          :schema $ quote $ Fn BrowserDataTransfer
            -> $ Option BrowserFile
            :features :js-ffi
        'fetch-files! $ %{} 'CodeEntry
          :code $ quote $ defn fetch-files! (on-done!)
            fn-type $ Fn
              Fn
                Result (List FileItemRecord) String
                -> Unit
                :features :io :js-ffi :state
              -> Unit
              :features :io :js-ffi :state
            ajax/get-json! |/api/files $ fn (res)
              fn-type $ Fn (Result JsonValue ajax/AjaxError) (-> Unit) (:features :io :js-ffi :state)
              on-done! $ match res
                (:err err)
                  Result :err $ :message err
                (:ok doc)
                  let?
                      obj $ expect-json-object doc
                      arr $ json-req-array obj |files
                    json->file-items-loop arr 0 (.len arr) ([])
          :schema $ quote $ Fn
            Fn
              Result (List FileItemRecord) String
              -> Unit
              :features :io :js-ffi :state
            -> Unit
            :features :io :js-ffi :state
        'fetch-health! $ %{} 'CodeEntry
          :code $ quote $ defn fetch-health! (on-done!)
            fn-type $ Fn
              Fn (Result HealthInfo String) (-> Unit) (:features :io :js-ffi :state)
              -> Unit
              :features :io :js-ffi :state
            ajax/get-json! |/health $ fn (res)
              fn-type $ Fn (Result JsonValue ajax/AjaxError) (-> Unit) (:features :io :js-ffi :state)
              on-done! $ match res
                (:err err)
                  Result :err $ :message err
                (:ok doc) (json->health-info doc)
          :schema $ quote $ Fn
            Fn (Result HealthInfo String) (-> Unit) (:features :io :js-ffi :state)
            -> Unit
            :features :io :js-ffi :state
        'fetch-me! $ %{} 'CodeEntry
          :code $ quote $ defn fetch-me! (on-done!)
            fn-type $ Fn
              Fn
                Result (Option AuthUser) String
                -> Unit
                :features :io :js-ffi :state
              -> Unit
              :features :io :js-ffi :state
            ajax/get-json! |/api/auth/me $ fn (res)
              fn-type $ Fn (Result JsonValue ajax/AjaxError) (-> Unit) (:features :io :js-ffi :state)
              on-done! $ match res
                (:err err)
                  if
                    = (:status err) 401
                    Result :ok None
                    Result :err $ :message err
                (:ok doc)
                  let?
                      obj $ expect-json-object doc
                    match (.get obj |user)
                      (:none) (Result :err "|missing user in /api/auth/me")
                      (:some u-doc)
                        let?
                            u $ json->auth-user u-doc
                          Result :ok $ Some u
          :schema $ quote $ Fn
            Fn
              Result (Option AuthUser) String
              -> Unit
              :features :io :js-ffi :state
            -> Unit
            :features :io :js-ffi :state
        'put-file-to-cos! $ %{} 'CodeEntry
          :code $ quote $ defn put-file-to-cos! (upload-url content-type file on-done!)
            fn-type $ Fn String String BrowserFile
              Fn (Result Unit String) (-> Unit) (:features :io :js-ffi :state)
              -> Unit
              :features :io :js-ffi :state
            let
                headers-host $ shared/headers-create
                _ $ shared/headers-set! headers-host |Content-Type content-type
                fail! $ fn (raw-err)
                  fn-type $ Fn (JsNullish JsObject) (-> Unit) (:features :io :js-ffi :state)
                  let
                      js-err $ shared/normalize-error raw-err
                    on-done! $ Result :err $ str "|COS 直传失败: " (:message js-err)
                fetch-res $ try-js $ js/fetch upload-url
                  js-object (:method |PUT) (:headers headers-host) (:body file)
              match fetch-res
                (:err err)
                  let
                      js-err $ shared/normalize-error err
                    on-done! $ Result :err $ str "|COS 直传请求失败: " (:message js-err)
                (:ok raw-promise)
                  let
                      p $ js-cast (js/Promise.resolve raw-promise) 'js-ffi.ajax/AjaxPromiseHost
                    p .then-observe!
                      fn (raw-resp)
                        fn-type $ Fn (JsNullish JsObject) (-> Unit) (:features :io :js-ffi :state)
                        match
                          try-js $ let
                              resp $ shared/response-host raw-resp
                              ok? $ resp.:ok?
                              status $ resp.:status
                            if ok?
                              on-done! $ Result :ok &unit
                              on-done! $ Result :err $ str "|COS 直传返回 HTTP " status
                          (:ok _) &unit
                          (:err resp-err)
                            let
                                js-err $ shared/normalize-error resp-err
                              on-done! $ Result :err $ str "|读取 COS 响应失败: " (:message js-err)
                      , fail!
                    , &unit
          :schema $ quote $ Fn String String BrowserFile
            Fn (Result Unit String) (-> Unit) (:features :io :js-ffi :state)
            -> Unit
            :features :io :js-ffi :state
        'request-presign! $ %{} 'CodeEntry
          :code $ quote $ defn request-presign! (file-name mime-type file-size on-done!)
            fn-type $ Fn String String Number
              Fn (Result PresignInfo String) (-> Unit) (:features :io :js-ffi :state)
              -> Unit
              :features :io :js-ffi :state
            let
                payload $ JsonValue :object $ {}
                  |file_name $ JsonValue :string file-name
                  |mime_type $ JsonValue :string mime-type
                  |file_size $ JsonValue :number file-size
              ajax/post-json! |/api/uploads/presign payload $ fn (res)
                fn-type $ Fn (Result JsonValue ajax/AjaxError) (-> Unit) (:features :io :js-ffi :state)
                on-done! $ match res
                  (:err err)
                    Result :err $ :message err
                  (:ok doc) (json->presign-info doc)
          :schema $ quote $ Fn String String Number
            Fn (Result PresignInfo String) (-> Unit) (:features :io :js-ffi :state)
            -> Unit
            :features :io :js-ffi :state
        'scan-qr-login! $ %{} 'CodeEntry
          :code $ quote $ defn scan-qr-login! ()
            fn-type $ Fn (-> Unit) (:features :io :js-ffi)
            let
                win $ js-cast js/window $ quote app.wasi.web-api/BrowserWindow
              win .scan-qr-login!
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi)
        'show-qr-login! $ %{} 'CodeEntry
          :code $ quote $ defn show-qr-login! ()
            fn-type $ Fn (-> Unit) (:features :io :js-ffi)
            let
                win $ js-cast js/window $ quote app.wasi.web-api/BrowserWindow
              win .show-qr-login!
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi)
        'submit-auth! $ %{} 'CodeEntry
          :code $ quote $ defn submit-auth! (mode username password invite-code nickname on-done!)
            fn-type $ Fn AuthMode String String String String
              Fn (Result AuthUser String) (-> Unit) (:features :io :js-ffi :state)
              -> Unit
              :features :io :js-ffi :state
            let
                url $ match mode
                  (:login) |/api/auth/login
                  (:register) |/api/auth/register
                payload $ match mode
                  (:login)
                    JsonValue :object $ {}
                      |username $ JsonValue :string username
                      |password $ JsonValue :string password
                  (:register)
                    JsonValue :object $ {}
                      |username $ JsonValue :string username
                      |password $ JsonValue :string password
                      |invite_code $ JsonValue :string invite-code
                      |nickname $ JsonValue :string nickname
              ajax/post-json! url payload $ fn (res)
                fn-type $ Fn (Result JsonValue ajax/AjaxError) (-> Unit) (:features :io :js-ffi :state)
                on-done! $ match res
                  (:err err)
                    Result :err $ :message err
                  (:ok doc)
                    let?
                        obj $ expect-json-object doc
                      match (.get obj |user)
                        (:none) (Result :err "|missing user in auth response")
                        (:some u-doc) (json->auth-user u-doc)
          :schema $ quote $ Fn AuthMode String String String String
            Fn (Result AuthUser String) (-> Unit) (:features :io :js-ffi :state)
            -> Unit
            :features :io :js-ffi :state
        'submit-logout! $ %{} 'CodeEntry
          :code $ quote $ defn submit-logout! (on-done!)
            fn-type $ Fn
              Fn (Result Unit String) (-> Unit) (:features :io :js-ffi :state)
              -> Unit
              :features :io :js-ffi :state
            ajax/post-json! |/api/auth/logout
              JsonValue :object $ {}
              fn (res)
                fn-type $ Fn (Result JsonValue ajax/AjaxError) (-> Unit) (:features :io :js-ffi :state)
                on-done! $ match res
                  (:err err)
                    Result :err $ :message err
                  (:ok _) (Result :ok &unit)
          :schema $ quote $ Fn
            Fn (Result Unit String) (-> Unit) (:features :io :js-ffi :state)
            -> Unit
            :features :io :js-ffi :state
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.wasi.web-api $ :require
          app.wasi.domain :refer $ AuthUser FileItemRecord HealthInfo PresignInfo expect-json-object json->auth-user json->file-item json->file-items-loop json->health-info json->presign-info json-req-array
          app.wasi.web-types :refer $ AuthMode
          js-ffi.ajax :as ajax
          js-ffi.shared :as shared
          respo.dom :refer $ DomElement
          respo.ffi.browser :refer $ query-selector
    'app.wasi.web-types $ %{} 'FileEntry
      :defs $ {}
        'AppStore $ %{} 'CodeEntry
          :code $ quote $ defstruct AppStore (:loading-session? Bool)
            :user $ Option AuthUser
            :health $ Option HealthInfo
            :tab TabKind
            :auth-mode AuthMode
            :auth-username String
            :auth-password String
            :auth-invite-code String
            :auth-nickname String
            :auth-busy? Bool
            :files $ List FileItemRecord
            :note-draft String
            :uploading? Bool
            :upload-label String
            :error-msg $ Option String
            :ok-msg $ Option String
          :schema $ quote StructDef
        'AuthMode $ %{} 'CodeEntry
          :code $ quote $ defenum AuthMode (:login) (:register)
          :schema $ quote EnumDef
        'TabKind $ %{} 'CodeEntry
          :code $ quote $ defenum TabKind (:files) (:account)
          :schema $ quote EnumDef
        'WebOp $ %{} 'CodeEntry
          :code $ quote $ defenum WebOp (:set-tab TabKind) (:set-auth-mode AuthMode) (:set-auth-username String) (:set-auth-password String) (:set-auth-invite-code String) (:set-auth-nickname String) (:submit-auth) (:logout) (:set-note-draft String) (:trigger-file-picker) (:copy-text String String) (:delete-file Number) (:refresh-all) (:clear-messages) (:show-qr-login) (:scan-qr-login)
          :schema $ quote EnumDef
        'apply-draft-op $ %{} 'CodeEntry
          :code $ quote $ defn apply-draft-op (store op)
            fn-type $ Fn AppStore WebOp $ -> AppStore
            match op
              (:set-tab tab) (.assoc store :tab tab)
              (:set-auth-mode mode)
                -> store (.assoc :auth-mode mode) (.assoc :error-msg None)
              (:set-auth-username s) (.assoc store :auth-username s)
              (:set-auth-password s) (.assoc store :auth-password s)
              (:set-auth-invite-code s) (.assoc store :auth-invite-code s)
              (:set-auth-nickname s) (.assoc store :auth-nickname s)
              (:set-note-draft s) (.assoc store :note-draft s)
              (:clear-messages)
                -> store (.assoc :error-msg None) (.assoc :ok-msg None)
              _ store
          :schema $ quote $ Fn AppStore WebOp (-> AppStore)
        'initial-store $ %{} 'CodeEntry
          :code $ quote $ defn initial-store ()
            fn-type $ Fn $ -> AppStore
            AppStore :loading-session? true :user None :health None :tab (TabKind :files) :auth-mode (AuthMode :login) :auth-username | :auth-password | :auth-invite-code | :auth-nickname | :auth-busy? false :files ([]) :note-draft | :uploading? false :upload-label | :error-msg None :ok-msg None
          :schema $ quote $ Fn (-> AppStore)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.wasi.web-types $ :require
          app.wasi.domain :refer $ AuthUser FileItemRecord HealthInfo
    'app.wasi.web-ui $ %{} 'FileEntry
      :defs $ {}
        'build-file-cards-loop $ %{} 'CodeEntry
          :code $ quote $ defn build-file-cards-loop (files i n acc)
            fn-type $ Fn (List FileItemRecord) Number Number (List ChildPair)
              -> $ List ChildPair
            if (>= i n) acc $ match (.get files i)
              (:none) acc
              (:some item)
                let
                    card $ keyed-element
                      str |file- $ :id item
                      comp-file-card item
                  recur files (+ i 1) n $ .append acc card
          :schema $ quote $ Fn (List FileItemRecord) Number Number (List ChildPair)
            -> $ List ChildPair
        'comp-account-tab $ %{} 'CodeEntry
          :code $ quote $ defn comp-account-tab (store user)
            fn-type $ Fn AppStore AuthUser $ -> Element
            let
                db-ok? $ match (:health store)
                  (:none) false
                  (:some h) (:db-ok h)
                cos-ok? $ match (:health store)
                  (:none) false
                  (:some h) (:cos-configured h)
              div
                {} $ :class-name |card
                div
                  {} $ :class-name |row-between
                  div ({})
                    div
                      {} $ :class-name |card-title
                      <> $ str (:nickname user) "| (@" (:username user) "|)"
                    div
                      {} $ :class-name |card-sub
                      <> $ str "|已上传 "
                        .len $ :files store
                        , "| 个文件"
                  div
                    {} $ :class-name |row-wrap
                    button
                      {} (:class-name "|btn btn-primary")
                        :on-click $ on-op $ WebOp :show-qr-login
                      <> "|手机扫码登录"
                    button
                      {} (:class-name |btn)
                        :on-click $ on-op $ WebOp :refresh-all
                      <> "|刷新列表"
                    button
                      {} (:class-name "|btn btn-danger")
                        :on-click $ on-op $ WebOp :logout
                      <> "|退出登录"
                div
                  {} $ :class-name |row-wrap
                  span
                    {} $ :class-name $ if db-ok? "|pill pill-ok" "|pill pill-warn"
                    <> $ if db-ok? "|Unionid 数据库：正常" "|Unionid 数据库：检查中"
                  span
                    {} $ :class-name $ if cos-ok? "|pill pill-ok" "|pill pill-warn"
                    <> $ if cos-ok? "|腾讯云 COS 直传：已配置" "|腾讯云 COS 直传：未配置"
          :schema $ quote $ Fn AppStore AuthUser (-> Element)
        'comp-app $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-app (store on-file!)
            if (:loading-session? store)
              div
                {} $ :class-name |app-shell
                div
                  {} $ :class-name |auth-wrap
                  div
                    {} $ :class-name |card
                    div
                      {} $ :class-name |empty-state
                      <> "|正在加载 File Paste..."
              match (:user store)
                (:none)
                  div
                    {} $ :class-name |app-shell
                    comp-auth-panel store
                (:some user)
                  div
                    {} $ :class-name |app-shell
                    comp-topbar store user
                    comp-banners store
                    match (:tab store)
                      (:files) (comp-files-tab store on-file!)
                      (:account) (comp-account-tab store user)
                    comp-mobile-tabbar store
          :schema $ quote $ Fn AppStore
            Fn BrowserFile (-> Unit) (:features :io :js-ffi :state)
            -> Component
            :features :js-ffi
        'comp-auth-panel $ %{} 'CodeEntry
          :code $ quote $ defn comp-auth-panel (store)
            fn-type $ Fn AppStore $ -> Element
            let
                register? $ match (:auth-mode store)
                  (:register) true
                  (:login) false
              div
                {} $ :class-name |auth-wrap
                div
                  {} $ :class-name |card
                  div
                    {} $ :class-name |auth-hero
                    span $ {} $ :class-name |auth-logo
                    div
                      {} $ :class-name |brand-title
                      <> "|File Paste"
                    div
                      {} $ :class-name |card-sub
                      <> "|剪贴板图片与文件快传 · COS 直传分享"
                  comp-banners store
                  div
                    {} $ :class-name |segmented
                    button
                      {}
                        :class-name $ if register? |seg-btn "|seg-btn seg-btn-active"
                        :on-click $ on-op $ WebOp :set-auth-mode (AuthMode :login)
                      <> "|登录"
                    button
                      {}
                        :class-name $ if register? "|seg-btn seg-btn-active" |seg-btn
                        :on-click $ on-op $ WebOp :set-auth-mode (AuthMode :register)
                      <> "|邀请码注册"
                  div
                    {} $ :class-name |field
                    span
                      {} $ :class-name |field-label
                      <> "|用户名"
                    input $ {} (:class-name |input) (:type |text) (:placeholder "|2-32 位不含空格")
                      :value $ :auth-username store
                      :on-input $ fn (e d!)
                        fn-type $ Fn RespoEvent
                          Fn WebOp (-> Unit) (:features :io :state)
                          -> Unit
                          :features :io :js-ffi :state
                        d! $ WebOp :set-auth-username $ read-event-value e
                  div
                    {} $ :class-name |field
                    span
                      {} $ :class-name |field-label
                      <> "|密码"
                    input $ {} (:class-name |input) (:type |password) (:placeholder "|至少 8 位密码")
                      :value $ :auth-password store
                      :on-input $ fn (e d!)
                        fn-type $ Fn RespoEvent
                          Fn WebOp (-> Unit) (:features :io :state)
                          -> Unit
                          :features :io :js-ffi :state
                        d! $ WebOp :set-auth-password $ read-event-value e
                  if register?
                    div
                      {} $ :class-name |field
                      span
                        {} $ :class-name |field-label
                        <> "|邀请码"
                      input $ {} (:class-name |input) (:type |text) (:placeholder "|请输入邀请码")
                        :value $ :auth-invite-code store
                        :on-input $ fn (e d!)
                          fn-type $ Fn RespoEvent
                            Fn WebOp (-> Unit) (:features :io :state)
                            -> Unit
                            :features :io :js-ffi :state
                          d! $ WebOp :set-auth-invite-code $ read-event-value e
                    span $ {}
                  if register?
                    div
                      {} $ :class-name |field
                      span
                        {} $ :class-name |field-label
                        <> "|昵称（可选）"
                      input $ {} (:class-name |input) (:type |text) (:placeholder "|显示名称")
                        :value $ :auth-nickname store
                        :on-input $ fn (e d!)
                          fn-type $ Fn RespoEvent
                            Fn WebOp (-> Unit) (:features :io :state)
                            -> Unit
                            :features :io :js-ffi :state
                          d! $ WebOp :set-auth-nickname $ read-event-value e
                    span $ {}
                  button
                    {} (:class-name "|btn btn-primary")
                      :disabled $ :auth-busy? store
                      :on-click $ on-op $ WebOp :submit-auth
                    <> $ if (:auth-busy? store) "|处理中..." $ if register? "|注册并进入" "|登录"
                  button
                    {} (:class-name |btn)
                      :disabled $ :auth-busy? store
                      :on-click $ on-op $ WebOp :scan-qr-login
                    <> "|扫码登录"
          :schema $ quote $ Fn AppStore (-> Element)
        'comp-banners $ %{} 'CodeEntry
          :code $ quote $ defn comp-banners (store)
            fn-type $ Fn AppStore $ -> Element
            let
                cos-missing? $ match (:health store)
                  (:some h)
                    not $ :cos-configured h
                  (:none) false
              div ({})
                match (:error-msg store)
                  (:none)
                    span $ {}
                  (:some msg)
                    div
                      {} $ :class-name "|banner banner-err"
                      span ({}) (<> msg)
                      button
                        {} (:class-name "|btn btn-sm")
                          :on-click $ on-op $ WebOp :clear-messages
                        <> "|关闭"
                match (:ok-msg store)
                  (:none)
                    span $ {}
                  (:some msg)
                    div
                      {} $ :class-name "|banner banner-ok"
                      span ({}) (<> msg)
                      button
                        {} (:class-name "|btn btn-sm")
                          :on-click $ on-op $ WebOp :clear-messages
                        <> "|关闭"
                if cos-missing?
                  div
                    {} $ :class-name "|banner banner-warn"
                    span ({}) (<> "|提示：当前后端尚未配置腾讯云 COS 密钥，上传预签名将返回 503，但列表与认证功能正常。")
                  span $ {}
          :schema $ quote $ Fn AppStore (-> Element)
        'comp-file-card $ %{} 'CodeEntry
          :code $ quote $ defn comp-file-card (item)
            fn-type $ Fn FileItemRecord $ -> Element
            let
                image? $ .starts-with? (:mime-type item) |image/
                md-text $ if image?
                  str |![ (:file-name item) "|](" (:public-url item) "|)"
                  str |[ (:file-name item) "|](" (:public-url item) "|)"
              div
                {} $ :class-name |file-card
                div
                  {} $ :class-name |file-preview
                  if image?
                    img $ {} (:class-name |file-thumb)
                      :src $ :public-url item
                      :alt $ :file-name item
                      :loading |lazy
                    div
                      {} $ :class-name |file-badge-icon
                      span
                        {} $ :class-name |file-badge-emoji
                        <> "|📄"
                      span ({})
                        <> $ :mime-type item
                div
                  {} $ :class-name |file-body
                  div
                    {} $ :class-name |file-name
                    <> $ :file-name item
                  if
                    not $ .empty? $ :note item
                    div
                      {} $ :class-name |file-note
                      <> $ :note item
                    span $ {}
                  div
                    {} $ :class-name |file-meta
                    span ({})
                      <> $ format-bytes $ :file-size item
                    span
                      {} $ :class-name |file-meta-sep
                      <> "|·"
                    span ({})
                      <> $ format-time-ms $ :created-at-ms item
                  div
                    {} $ :class-name |file-actions
                    button
                      {} (:class-name |card-action)
                        :on-click $ on-op $ WebOp :copy-text (:public-url item) "|已复制直链"
                      <> "|复制链接"
                    button
                      {} (:class-name |card-action)
                        :on-click $ on-op $ WebOp :copy-text md-text "|已复制 Markdown"
                      <> |Markdown
                    a
                      {} (:class-name |card-action)
                        :href $ :public-url item
                        :target |_blank
                        :rel "|noopener noreferrer"
                      <> "|打开"
                    button
                      {} (:class-name "|card-action card-action-danger")
                        :on-click $ on-op $ WebOp :delete-file (:id item)
                      <> "|删除"
          :schema $ quote $ Fn FileItemRecord (-> Element)
        'comp-files-tab $ %{} 'CodeEntry
          :code $ quote $ defn comp-files-tab (store on-file!)
            fn-type $ Fn AppStore
              Fn BrowserFile (-> Unit) (:features :io :js-ffi :state)
              -> Element
            let
                files $ :files store
              div
                {} $ :style $ {} (:display :flex) (:flex-direction :column) (:gap |16px)
                div
                  {} $ :class-name |card
                  div
                    {} (:class-name |paste-zone)
                      :on-click $ on-op $ WebOp :trigger-file-picker
                      :on-dragover $ fn (e _d!)
                        fn-type $ Fn RespoEvent
                          Fn WebOp (-> Unit) (:features :io :state)
                          -> Unit
                          :features :io :js-ffi :state
                        let
                            ev $ js-cast (:event e) 'app.wasi.web-api/BrowserDragEvent
                          ev .prevent-default!
                          , &unit
                      :on-drop $ fn (e _d!)
                        fn-type $ Fn RespoEvent
                          Fn WebOp (-> Unit) (:features :io :state)
                          -> Unit
                          :features :io :js-ffi :state
                        let
                            ev $ js-cast (:event e) 'app.wasi.web-api/BrowserDragEvent
                            _ $ ev .prevent-default!
                          match
                            js-nullish->option $ ev.:data-transfer
                            (:none) &unit
                            (:some dt)
                              match (extract-first-file dt)
                                (:none) &unit
                                (:some f) (on-file! f)
                    div
                      {} $ :class-name |paste-zone-icon
                      <> $ if (:uploading? store) "|⏳" "|📋"
                    div
                      {} $ :class-name |paste-zone-title
                      <> $ if (:uploading? store)
                        str "|正在上传: " $ :upload-label store
                        , "|按 Ctrl+V / Cmd+V 直接粘贴图片，或点击选择文件上传"
                    div
                      {} $ :class-name |paste-zone-sub
                      <> "|也支持拖拽文件到此区域 · 直传腾讯云 COS"
                  input $ {} (:id |fp-file-input) (:class-name |hidden-file-input) (:type |file)
                    :on-change $ fn (e _d!)
                      fn-type $ Fn RespoEvent
                        Fn WebOp (-> Unit) (:features :io :state)
                        -> Unit
                        :features :io :js-ffi :state
                      let
                          dom-ev $ :event e
                        match
                          js-nullish->option $ dom-ev :target
                          (:none) &unit
                          (:some target)
                            match (extract-file-from-input-target target)
                              (:none) &unit
                              (:some f) (on-file! f)
                  div
                    {} $ :class-name |field
                    span
                      {} $ :class-name |field-label
                      <> "|备注（可选，上传时自动附带）"
                    input $ {} (:class-name |input) (:type |text) (:placeholder "|例如：接口截图、设计稿、日志附件...")
                      :value $ :note-draft store
                      :on-input $ fn (e d!)
                        fn-type $ Fn RespoEvent
                          Fn WebOp (-> Unit) (:features :io :state)
                          -> Unit
                          :features :io :js-ffi :state
                        d! $ WebOp :set-note-draft $ read-event-value e
                div
                  {} $ :class-name |row-between
                  div
                    {} $ :class-name |card-title
                    <> $ str "|我的文件 (" (.len files) "|)"
                  button
                    {} (:class-name "|btn btn-sm")
                      :on-click $ on-op $ WebOp :refresh-all
                    <> "|刷新"
                if (.empty? files)
                  div
                    {} $ :class-name |card
                    div
                      {} $ :class-name |empty-state
                      <> "|还没有上传过文件。试着截一张图，在这里按 Ctrl+V / Cmd+V 吧！"
                  keyed->
                    {} $ :class-name |file-grid
                    build-file-cards-loop files 0 (.len files) ([])
          :schema $ quote $ Fn AppStore
            Fn BrowserFile (-> Unit) (:features :io :js-ffi :state)
            -> Element
        'comp-mobile-tabbar $ %{} 'CodeEntry
          :code $ quote $ defn comp-mobile-tabbar (store)
            fn-type $ Fn AppStore $ -> Element
            let
                tab $ :tab store
                files-active? $ tab-eq? tab $ TabKind :files
                acct-active? $ tab-eq? tab $ TabKind :account
              div
                {} $ :class-name |mobile-tabbar
                button
                  {}
                    :class-name $ if files-active? "|tab-btn tab-btn-active" |tab-btn
                    :on-click $ on-op $ WebOp :set-tab (TabKind :files)
                  span
                    {} $ :class-name |tab-indicator
                    <> "|📋"
                  span ({}) (<> "|文件")
                button
                  {}
                    :class-name $ if acct-active? "|tab-btn tab-btn-active" |tab-btn
                    :on-click $ on-op $ WebOp :set-tab (TabKind :account)
                  span
                    {} $ :class-name |tab-indicator
                    <> "|👤"
                  span ({}) (<> "|账户")
          :schema $ quote $ Fn AppStore (-> Element)
        'comp-topbar $ %{} 'CodeEntry
          :code $ quote $ defn comp-topbar (store user)
            fn-type $ Fn AppStore AuthUser $ -> Element
            let
                tab $ :tab store
                files-active? $ tab-eq? tab $ TabKind :files
                acct-active? $ tab-eq? tab $ TabKind :account
              div
                {} $ :class-name |topbar
                div
                  {} $ :class-name |brand
                  span $ {} $ :class-name |brand-logo
                  div ({})
                    div
                      {} $ :class-name |brand-title
                      <> "|File Paste"
                    div
                      {} $ :class-name |brand-sub
                      <> $ str (:nickname user) "| · 按 Ctrl+V / Cmd+V 快传"
                div
                  {} $ :class-name |desktop-nav
                  button
                    {}
                      :class-name $ if files-active? "|nav-btn nav-btn-active" |nav-btn
                      :on-click $ on-op $ WebOp :set-tab (TabKind :files)
                    <> "|文件画廊"
                  button
                    {}
                      :class-name $ if acct-active? "|nav-btn nav-btn-active" |nav-btn
                      :on-click $ on-op $ WebOp :set-tab (TabKind :account)
                    <> "|账户"
          :schema $ quote $ Fn AppStore AuthUser (-> Element)
        'format-bytes $ %{} 'CodeEntry
          :code $ quote $ defn format-bytes (n)
            fn-type $ Fn Number $ -> String
            cond
                < n 1024
                str n "| B"
              (< n 1048576)
                let
                    kb10 $ floor $ / (* n 10) 1024
                    whole $ floor $ / kb10 10
                    frac $ - kb10 $ * whole 10
                  str whole |. frac "| KB"
              true $ let
                  mb10 $ floor $ / (* n 10) 1048576
                  whole $ floor $ / mb10 10
                  frac $ - mb10 $ * whole 10
                str whole |. frac "| MB"
          :schema $ quote $ Fn Number (-> String)
        'format-time-ms $ %{} 'CodeEntry
          :code $ quote $ defn format-time-ms (ms)
            fn-type $ Fn Number $ -> String
            let
                sec $ floor $ / ms 1000
                mins $ floor $ / sec 60
                s $ - sec $ * mins 60
                hrs $ floor $ / mins 60
                m $ - mins $ * hrs 60
                hrs8 $ + hrs 8
                days $ floor $ / hrs8 24
                h $ - hrs8 $ * days 24
              str (pad2 h) |: (pad2 m) |: (pad2 s) "| (UTC+8)"
          :schema $ quote $ Fn Number (-> String)
        'on-op $ %{} 'CodeEntry
          :code $ quote $ defn on-op (op)
            fn-type $ Fn WebOp $ ->
              Fn RespoEvent
                Fn WebOp (-> Unit) (:features :io :state)
                -> Unit
                :features :io :state
            fn (_e d!)
              fn-type $ Fn RespoEvent
                Fn WebOp (-> Unit) (:features :io :state)
                -> Unit
                :features :io :state
              d! op
          :schema $ quote $ Fn WebOp
            -> $ Fn RespoEvent
              Fn WebOp (-> Unit) (:features :io :state)
              -> Unit
              :features :io :state
        'pad2 $ %{} 'CodeEntry
          :code $ quote $ defn pad2 (n)
            fn-type $ Fn Number $ -> String
            if (< n 10) (str |0 n) (str n)
          :schema $ quote $ Fn Number (-> String)
        'read-event-value $ %{} 'CodeEntry
          :code $ quote $ defn read-event-value (e)
            fn-type $ Fn RespoEvent (-> String) (:features :js-ffi)
            let
                dom-ev $ :event e
              match
                js-nullish->option $ dom-ev :target
                (:none) |
                (:some target) (target :value)
          :schema $ quote $ Fn RespoEvent (-> String) (:features :js-ffi)
        'tab-eq? $ %{} 'CodeEntry
          :code $ quote $ defn tab-eq? (a b)
            fn-type $ Fn TabKind TabKind $ -> Bool
            = (tab-tag a) (tab-tag b)
          :schema $ quote $ Fn TabKind TabKind (-> Bool)
        'tab-tag $ %{} 'CodeEntry
          :code $ quote $ defn tab-tag (t)
            fn-type $ Fn TabKind $ -> String
            match t
              (:files) |files
              (:account) |account
          :schema $ quote $ Fn TabKind (-> String)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.wasi.web-ui $ :require
          app.wasi.domain :refer $ AuthUser FileItemRecord
          app.wasi.web-api :refer $ BrowserDragEvent BrowserFile extract-file-from-input-target extract-first-file
          app.wasi.web-types :refer $ AppStore AuthMode TabKind WebOp
          respo.core :refer $ <> a button defcomp div img input keyed-> keyed-element span
          respo.schema :refer $ ChildPair Component Element RespoEvent
