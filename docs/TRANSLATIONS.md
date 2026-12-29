# Translations (owner pick 5A, 14 Dec 2026)

Psst's app and widgets in the five languages the App Store pages already have. English stays the
development language. Source of truth: `Psst/Localizable.xcstrings` (app) and
`PsstWidget/Localizable.xcstrings` (widgets, Control Center button, Shortcuts action). This page is
the same text laid out for review; change a translation in the catalog (Xcode's String Catalog
editor) and here together.

## How it is set up

- Languages: Turkish (`tr`), Spanish for Mexico and Latin America (`es-419`), German (`de`),
  Japanese (`ja`), Portuguese (Brazil) (`pt-BR`).
- Spanish is `es-419`, not `es-MX`: iOS falls back from Español (México) to Latin American Spanish
  (`es-MX` → `es-419` → `es`), so Mexican users get it, and so do the rest of Latin America and
  Spanish (US). An `es-MX`-only catalog would not reach someone whose iPhone is set to Español
  (Latinoamérica). App Store Connect lists the binary's language as Spanish (Latin America); the
  App Store page stays Spanish (Mexico). Spain (`es-ES`) still falls back to English.
- Voice: short, warm and casual, second person: Turkish *sen*, German *du*, Spanish *tú*,
  Portuguese *você*, Japanese light です/ます.
- Never translated: the names Psst, Psst+ and Super Psst; the signal word "psst" where it is the
  brand (the wordmark, the arrival's big "psst" and "super psst", the widget's "psst"); the Psst+
  "your word" chips (psst, hey, boop, oi, yo, hiii, mwah, psst psst); people's names, invite codes
  and links. Sentences that use "psst" as a verb are translated around it.
- Terms used throughout: band = *şerit* / *franja* / *Streifen* / 帯 / *faixa*; doodle =
  *karalama* / *dibujito* / *Kritzelei* / らくがき / *rabisco*; streak = *seri* / *racha* /
  *Serie* / 連続記録 / *sequência*; to psst = *psst at* / *mandar un psst* / *ein Psst schicken*
  (also *pssten*) / Psstする / *mandar um psst*.
- Plurals: counts use the catalog's plural rules (German, Spanish and Portuguese have one/other;
  Turkish and Japanese don't change the noun). English only gained plural forms where the code
  already said "1 day" (days left on a group code, the share card's streak).
- `%@` is a name or a piece of text, `%lld` a number; `%1$@`/`%2$@` put them in another order.

## Not localized (on purpose)

- Push notifications written by the server (`supabase/functions`) stay English for now; see the
  report that came with this change for the list.
- The share message's ` (code K7QX4MPA)` stays English after the translated sentence, because
  pasting a message finds the code after the word "code".
- The weekly recap's date range ("Oct 5 – 11") is built from localized month and day names but in
  English order.
- Sample names (Mia, Alex, Kim, Ada) and the code placeholder ABCDEFGH.

Rows marked ⚑ are ones I'm unsure about or that need a look on a device (long words in band-size
type, iOS menu names, Turkish suffixes on names).


## Home

| English | tr | es-MX (es-419) | de | ja | pt-BR |
|---|---|---|---|---|---|
| Couldn't load your people. | Kişilerin yüklenemedi. | No se pudo cargar a tu gente. | Deine Leute konnten nicht geladen werden. | メンバーを読み込めませんでした。 | Não deu para carregar sua galera. |
| Try again | Tekrar dene | Reintentar | Nochmal | もう一度 | Tentar de novo |
| Waiting for a connection… | Bağlantı bekleniyor… | Esperando conexión… | Warte auf Verbindung … | 接続を待っています… | Esperando conexão… |
| Loading your people… | Kişilerin yükleniyor… | Cargando a tu gente… | Lade deine Leute … | メンバーを読み込み中… | Carregando sua galera… |
| No one called “%@” | “%@” adında kimse yok | Nadie se llama “%@” | Niemand namens „%@“ | 「%@」という人はいません | Ninguém chamado “%@” |
| I'm here! | Buradayım! | ¡Aquí estoy! | Hier bin ich! | いるよ！ | Tô aqui! |
| Search people | Kişi ara | Buscar personas | Leute suchen | メンバーを検索 | Buscar pessoas |
| Clear search | Aramayı temizle | Borrar búsqueda | Suche löschen | 検索をクリア | Limpar busca |
| Settings | Ayarlar | Ajustes | Einstellungen | 設定 | Ajustes |
| Your word, sounds, icons and colours. | Kelimen, sesler, simgeler ve renkler. | Tu palabra, sonidos, íconos y colores. | Dein Wort, Töne, Icons und Farben. | あなたの言葉、サウンド、アイコン、カラー。 | Sua palavra, sons, ícones e cores. |
| An optional one-time unlock. | İsteğe bağlı, tek seferlik kilit açma. | Un desbloqueo opcional de un solo pago. | Optional, einmal freischalten. | 任意の買い切りアンロック。 | Um desbloqueio opcional, pago uma vez. |
| Refresh | Yenile | Actualizar | Aktualisieren | 更新 | Atualizar |
| %@ sent to %@ | %2$@: %1$@ gönderildi | %1$@ enviado a %2$@ | %1$@ an %2$@ gesendet | %2$@に%1$@を送りました | %1$@ enviado para %2$@ |
| Paused for %@, so nobody gets flooded | %@ için kısa bir mola, kimse boğulmasın diye | Pausa con %@ para no saturar a nadie | Kurze Pause bei %@, damit niemand überflutet wird | %@への送信を一時停止中。送りすぎ防止です | Pausa com %@ para ninguém ser inundado |
| Didn't make it to %@ | %@ kişisine ulaşmadı | No le llegó a %@ | Kam bei %@ nicht an | %@に届きませんでした | Não chegou para %@ |
| Invite someone | Birini davet et | Invitar a alguien | Jemanden einladen | 誰かを招待 | Convidar alguém |
| Tap the cat on a band for Super Psst | Super Psst için bir şeritteki kediye dokun | Toca el gato de una franja para un Super Psst | Tippe auf die Katze in einem Streifen für Super Psst | 帯のネコをタップでSuper Psst | Toque no gato de uma faixa para um Super Psst |
| Got it | Tamam | Entendido | Alles klar | OK | Entendi |
| Couldn't refresh your people | Kişilerin yenilenemedi | No se pudo actualizar a tu gente | Deine Leute konnten nicht aktualisiert werden | メンバーを更新できませんでした | Não deu para atualizar sua galera |
| Offline · taps won't get through | Çevrimdışı · dokunuşlar gitmez | Sin conexión · los toques no llegan | Offline · Tipper kommen nicht an | オフライン・タップは届きません | Offline · os toques não chegam |
| Notifications off | Bildirimler kapalı | Notificaciones desactivadas | Mitteilungen aus | 通知オフ | Notificações desativadas |
| Turn on | Aç | Activar | Einschalten | オンにする | Ativar |
| A new Psst is ready | Yeni bir Psst hazır | Hay un Psst nuevo | Ein neues Psst ist da | 新しいPsstが出ました | Tem um Psst novo |
| Update | Güncelle | Actualizar | Aktualisieren | アップデート | Atualizar |
| OK | Tamam | OK | OK | OK | OK |
| Couldn't send that drawing to %@. Draw another? | Bu çizim %@ kişisine gönderilemedi. Yenisini çizer misin? | No se pudo enviar ese dibujo a %@. ¿Dibujas otro? | Die Zeichnung an %@ ging nicht raus. Noch eine malen? | %@にその絵を送れませんでした。もう一枚描きますか？ | Não deu para enviar esse desenho para %@. Desenha outro? |
| Draw | Çiz | Dibujar | Malen | 描く | Desenhar |
| Couldn't send that drawing to %@. | Bu çizim %@ kişisine gönderilemedi. | No se pudo enviar ese dibujo a %@. | Die Zeichnung an %@ ging nicht raus. | %@にその絵を送れませんでした。 | Não deu para enviar esse desenho para %@. |
| I HAVE A CODE | KODUM VAR | TENGO UN CÓDIGO | ICH HAB EINEN CODE | コードを持ってる | TENHO UM CÓDIGO |
| Someone invited you | Biri seni davet etti | Alguien te invitó | Jemand hat dich eingeladen | 招待されました | Alguém te convidou |
| I have a code | Kodum var | Tengo un código | Ich hab einen Code | コードを持ってる | Tenho um código |
| Enter or paste the invite code someone sent you. | Sana gönderilen davet kodunu yaz ya da yapıştır. | Escribe o pega el código que te enviaron. | Gib den Einladungscode ein, den du bekommen hast, oder füge ihn ein. | 届いた招待コードを入力するか貼り付けてください。 | Digite ou cole o código de convite que te mandaram. |
| PSST SOMEONE NEW ⚑ | YENİ BİRİNE PSST | PSST A ALGUIEN NUEVO | PSST AN JEMAND NEUES | 新しい人にPSST | PSST PRA ALGUÉM NOVO |
| Psst someone new | Yeni birine psst | Psst a alguien nuevo | Psst an jemand Neues | 新しい人にPsst | Psst pra alguém novo |
| Your Psst is the invite. | Psst'in davetin olur. | Tu Psst es la invitación. | Dein Psst ist die Einladung. | あなたのPsstが招待状になります。 | Seu Psst é o convite. |
| Share my invite | Davetimi paylaş | Compartir mi invitación | Meine Einladung teilen | 招待をシェア | Compartilhar meu convite |
| Shares a link with your Psst. They join when they open it. | Psst'inle bir bağlantı paylaşır. Açınca katılırlar. | Comparte un enlace con tu Psst. Se unen al abrirlo. | Teilt einen Link mit deinem Psst. Beim Öffnen sind sie dabei. | Psst付きのリンクをシェアします。開くと参加できます。 | Compartilha um link com seu Psst. A pessoa entra quando abrir. |
| Doodle for %@ | %@ için karalama | Dibujito para %@ | Kritzelei für %@ | %@にらくがき | Rabisco para %@ |
| Super Psst… | Super Psst… | Super Psst… | Super Psst … | Super Psst… | Super Psst… |
| Colour… | Renk… | Color… | Farbe … | カラー… | Cor… |
| Super Psst | Super Psst | Super Psst | Super Psst | Super Psst | Super Psst |
| Doodle ⚑ | Karalama | Dibujito | Kritzelei | らくがき | Rabisco |
| Manage %@ | %@ kişisini yönet | Gestionar a %@ | %@ verwalten | %@を管理 | Gerenciar %@ |
| Move up | Yukarı taşı | Mover arriba | Nach oben | 上へ移動 | Mover para cima |
| Move down | Aşağı taşı | Mover abajo | Nach unten | 下へ移動 | Mover para baixo |
| Super Psst for %@ | %@ için Super Psst | Super Psst para %@ | Super Psst für %@ | %@にSuper Psst | Super Psst para %@ |
| Sending… | Gönderiliyor… | Enviando… | Wird gesendet … | 送信中… | Enviando… |
| Sent | Gönderildi | Enviado | Gesendet | 送信済み | Enviado |
| Didn't make it · tap to try again | Ulaşmadı · tekrar denemek için dokun | No llegó · toca para reintentar | Kam nicht an · tippen für nochmal | 届かず・タップで再送 | Não chegou · toque para tentar de novo |
| Try again in %@ | %@ sonra tekrar dene | Reintenta en %@ | Nochmal in %@ | %@後にもう一度 | Tente de novo em %@ |
| Retries %@. | %@ yeniden denenir. | Reintenta el %@. | Sendet %@ erneut. | %@を再送します。 | Tenta o %@ de novo. |
| Paused after several taps, so nobody gets flooded. | Birkaç dokunuştan sonra mola, kimse boğulmasın diye. | En pausa tras varios toques para no saturar a nadie. | Pause nach mehreren Tippern, damit niemand überflutet wird. | 連続タップのため一時停止中。送りすぎ防止です。 | Pausa depois de vários toques, para ninguém ser inundado. |
| Sending. | Gönderiliyor. | Enviando. | Wird gesendet. | 送信中。 | Enviando. |
| Sends a Psst. Actions: Super Psst, Doodle. | Psst gönderir. Eylemler: Super Psst, Karalama. | Envía un Psst. Acciones: Super Psst, Dibujito. | Sendet ein Psst. Aktionen: Super Psst, Kritzelei. | Psstを送ります。アクション：Super Psst、らくがき。 | Envia um Psst. Ações: Super Psst, Rabisco. |
| Not now | Şimdi değil | Ahora no | Nicht jetzt | 今はしない | Agora não |
| Tap a band to psst | Psst atmak için bir şeride dokun | Toca una franja para mandar un psst | Tippe auf einen Streifen für ein Psst | 帯をタップしてPsst | Toque numa faixa pra mandar um psst |
| Tap the cat for Super Psst | Super Psst için kediye dokun | Toca el gato para un Super Psst | Tippe auf die Katze für Super Psst | ネコをタップでSuper Psst | Toque no gato para um Super Psst |
| Hold a band to doodle | Karalamak için bir şeride basılı tut | Mantén una franja para dibujar | Halte einen Streifen zum Kritzeln | 帯を長押しでらくがき | Segure uma faixa para rabiscar |
| Tap anywhere to start | Başlamak için herhangi bir yere dokun | Toca donde sea para empezar | Tippe irgendwo, um loszulegen | どこかをタップして始める | Toque em qualquer lugar para começar |
| Tip: tap a band to send a Psst. Tap the cat for Super Psst. Hold a band to doodle, change colours, move or manage people. | İpucu: Psst göndermek için bir şeride dokun. Super Psst için kediye dokun. Karalamak, renk değiştirmek, taşımak ya da kişileri yönetmek için bir şeride basılı tut. | Consejo: toca una franja para enviar un Psst. Toca el gato para un Super Psst. Mantén una franja para dibujar, cambiar colores, mover o gestionar personas. | Tipp: Tippe auf einen Streifen, um ein Psst zu senden. Tippe auf die Katze für Super Psst. Halte einen Streifen, um zu kritzeln, Farben zu ändern, zu verschieben oder Leute zu verwalten. | ヒント：帯をタップでPsstを送信。ネコをタップでSuper Psst。帯を長押しで、らくがき・カラー変更・並べ替え・管理ができます。 | Dica: toque numa faixa para enviar um Psst. Toque no gato para um Super Psst. Segure uma faixa para rabiscar, mudar cores, mover ou gerenciar pessoas. |
| Dismisses the tip. | İpucunu kapatır. | Cierra el consejo. | Schließt den Tipp. | ヒントを閉じます。 | Fecha a dica. |
| Draw them something for their widget. | Widget'ları için bir şey çiz. | Dibújale algo para su widget. | Mal ihnen was für ihr Widget. | 相手のウィジェットに何か描こう。 | Desenhe algo para o widget da pessoa. |
| New: hold a band, or use the Doodle action, to draw someone a doodle for their widget. | Yeni: birinin widget'ı için karalama çizmek üzere bir şeride basılı tut ya da Karalama eylemini kullan. | Nuevo: mantén una franja o usa la acción Dibujito para dibujarle algo a alguien para su widget. | Neu: Halte einen Streifen oder nutze die Aktion „Kritzelei“, um jemandem was fürs Widget zu malen. | 新機能：帯を長押しするか「らくがき」アクションで、相手のウィジェットにらくがきを描けます。 | Novo: segure uma faixa ou use a ação Rabisco para desenhar algo para o widget de alguém. |
| Time for a quick update | Hızlı bir güncelleme zamanı | Hora de una actualización rápida | Zeit für ein kurzes Update | アップデートの時間です | Hora de uma atualização rápida |
| This version of Psst can't connect any more. The new one is free and takes a few seconds. | Psst'in bu sürümü artık bağlanamıyor. Yenisi ücretsiz ve birkaç saniye sürer. | Esta versión de Psst ya no puede conectarse. La nueva es gratis y tarda unos segundos. | Diese Psst-Version kann sich nicht mehr verbinden. Die neue ist kostenlos und in Sekunden da. | このバージョンのPsstは接続できなくなりました。新しいバージョンは無料で、数秒で入ります。 | Esta versão do Psst não conecta mais. A nova é grátis e leva poucos segundos. |
| UPDATE PSST | PSST'İ GÜNCELLE | ACTUALIZAR PSST | PSST AKTUALISIEREN | PSSTをアップデート | ATUALIZAR PSST |
| Update Psst | Psst'i güncelle | Actualizar Psst | Psst aktualisieren | Psstをアップデート | Atualizar Psst |
| Opens Psst in the App Store. | Psst'i App Store'da açar. | Abre Psst en el App Store. | Öffnet Psst im App Store. | App StoreでPsstを開きます。 | Abre o Psst na App Store. |
| wants to psst you ⚑ | sana psst atmak istiyor | quiere mandarte un psst | will dir ein Psst schicken | があなたにPsstしたがっています | quer te mandar um psst |
| First, what should %@ call you? | Önce, %@ sana ne desin? | Primero, ¿cómo te dice %@? | Zuerst: Wie soll %@ dich nennen? | まず、%@にどう呼ばれたい？ | Primeiro, como %@ deve te chamar? |
| Continue | Devam | Continuar | Weiter | 続ける | Continuar |
| Sent %@ ⚑ | %@ gönderildi | Enviado %@ | Gesendet %@ | %@ 送信 | Enviado %@ |
| Received %@ | %@ alındı | Recibido %@ | Empfangen %@ | %@ 受信 | Recebido %@ |
| · seen | · görüldü | · visto | · gesehen | ・既読 | · visto |
| seen | görüldü | visto | gesehen | 既読 | visto |
| sent | gönderildi | enviado | gesendet | 送信済み | enviado |
| Psst seen | Psst görüldü | Psst visto | Psst gesehen | Psst既読 | Psst visto |
| Psst sent | Psst gönderildi | Psst enviado | Psst gesendet | Psst送信済み | Psst enviado |
| %lld days in a row | Üst üste %lld gün | one: %lld día seguido / other: %lld días seguidos | one: %lld Tag in Folge / other: %lld Tage in Folge | %lld日連続 | one: %lld dia seguido / other: %lld dias seguidos |
| %lld-day streak | %lld günlük seri | Racha de %lld días | %lld-Tage-Serie | %lld日連続 | Sequência de %lld dias |
| Just now | Az önce | Justo ahora | Gerade eben | たった今 | Agora mesmo |
| just now ⚑ | Az önce | justo ahora | gerade eben | たった今 | agora mesmo |
| Yesterday | Dün | Ayer | Gestern | 昨日 | Ontem |
| yesterday | Dün | ayer | gestern | 昨日 | ontem |
| %lldm ago | %lld dk önce | hace %lld min | vor %lld Min. | %lld分前 | há %lld min |

- ⚑ **PSST SOMEONE NEW**: Band-size title (40 pt, Inter Tight Black). Must fit one line on a small iPhone; German and Spanish are the longest.
- ⚑ **Doodle**: The doodle term used everywhere: tr karalama, es-MX dibujito, de Kritzelei, ja らくがき, pt-BR rabisco.
- ⚑ **wants to psst you**: Shown under the inviter's name (KIM / wants to psst you). Japanese reads as a continuation of the name.
- ⚑ **Sent %@**: Turkish and Japanese put the time first (5 dk önce gönderildi / 5分前 送信).
- ⚑ **just now**: Mid-sentence form (Sent just now). Turkish keeps the capital because the time comes first.

## Arrival (full-screen moment)

| English | tr | es-MX (es-419) | de | ja | pt-BR |
|---|---|---|---|---|---|
| %lld of %lld | %1$lld / %2$lld | %1$lld de %2$lld | %1$lld von %2$lld | %1$lld / %2$lld | %1$lld de %2$lld |
| %@ from %@ | %2$@: %1$@ | %1$@ de %2$@ | %1$@ von %2$@ | %2$@から%1$@ | %1$@ de %2$@ |
| Psst from %@ | %@ kişisinden Psst | Psst de %@ | Psst von %@ | %@からPsst | Psst de %@ |
| Super Psst from %@ | %@ kişisinden Super Psst | Super Psst de %@ | Super Psst von %@ | %@からSuper Psst | Super Psst de %@ |
| %@ drew you a doodle | %@ sana bir karalama çizdi | %@ te hizo un dibujito | %@ hat dir was gekritzelt | %@があなたにらくがきを描きました | %@ fez um rabisco pra você |
| %@ is in. You're connected. | %@ geldi. Artık bağlısınız. | %@ ya está. Están conectados. | %@ ist dabei. Ihr seid verbunden. | %@が参加しました。つながりました。 | %@ entrou. Vocês estão conectados. |
| Same moment. You and %@ pssted each other at the same time. | Aynı an. Sen ve %@ aynı anda birbirinize psst attınız. | Mismo momento. Tú y %@ se mandaron un psst al mismo tiempo. | Gleicher Moment. Du und %@ habt euch gleichzeitig gepsstet. | 同じ瞬間。あなたと%@が同時にPsstしました。 | Mesmo momento. Você e %@ mandaram psst ao mesmo tempo. |
| Sends a Psst back. | Geri Psst gönderir. | Responde con un Psst. | Schickt ein Psst zurück. | Psstを送り返します。 | Manda um Psst de volta. |
| Sends your first Psst. | İlk Psst'ini gönderir. | Envía tu primer Psst. | Schickt dein erstes Psst. | 最初のPsstを送ります。 | Envia seu primeiro Psst. |
| Closes. | Kapatır. | Cierra. | Schließt. | 閉じます。 | Fecha. |
| Close | Kapat | Cerrar | Schließen | 閉じる | Fechar |
| Pick your own word | Kendi kelimeni seç | Elige tu propia palabra | Wähl dein eigenes Wort | 自分の言葉を選ぶ | Escolha sua própria palavra |
| Hide doodle | Karalamayı gizle | Ocultar dibujito | Kritzelei ausblenden | らくがきを非表示 | Ocultar rabisco |
| Block %@ | %@ kişisini engelle | Bloquear a %@ | %@ blockieren | %@をブロック | Bloquear %@ |
| Report %@ | %@ kişisini bildir | Reportar a %@ | %@ melden | %@を報告 | Denunciar %@ |
| %@'s word · Pick yours › ⚑ | %@ kelimesi · Seninkini seç › | Palabra de %@ · Elige la tuya › | Wort von %@ · Wähl deins › | %@の言葉・自分のを選ぶ › | Palavra de %@ · Escolha a sua › |
| More | Diğer | Más | Mehr | その他 | Mais |
| FROM ⚑ | GÖNDEREN | DE | VON | FROM | DE |
| drew you something ✎ | sana bir şey çizdi ✎ | te dibujó algo ✎ | hat dir was gemalt ✎ | 何か描いてくれたよ ✎ | desenhou algo pra você ✎ |
| IS IN ⚑ | GELDİ | YA ESTÁ | IST DABEI | 参加！ | ENTROU |
| is in | geldi | ya está | ist dabei | 参加！ | entrou |
| CLOSE | KAPAT | CERRAR | SCHLIESSEN | 閉じる | FECHAR |
| PSST BACK ⚑ | SEN DE PSST | PSST DE VUELTA | PSST ZURÜCK | PSSTを返す | PSST DE VOLTA |
| PSST %@ | PSST AT: %@ | PSST A %@ | PSST AN %@ | %@にPSST | PSST PARA %@ |
| You | Sen | Tú | Du | あなた | Você |
| SAME MOMENT | AYNI AN | MISMO MOMENTO | GLEICHER MOMENT | 同じ瞬間 | MESMO MOMENTO |
| Drawn %@, before you had Psst | Psst'in yokken %@ çizildi | Dibujado %@, antes de que tuvieras Psst | Gemalt %@, bevor du Psst hattest | %@、Psstを入れる前に描かれました | Desenhado %@, antes de você ter o Psst |
| Sent %@, before you had Psst | Psst'in yokken %@ gönderildi | Enviado %@, antes de que tuvieras Psst | Gesendet %@, bevor du Psst hattest | %@、Psstを入れる前に送られました | Enviado %@, antes de você ter o Psst |

- ⚑ **%@'s word · Pick yours ›**: Turkish avoids the possessive suffix on the name (it depends on the name's last vowel).
- ⚑ **FROM**: Japanese keeps FROM as a design label above the name; change to 差出人 if preferred.
- ⚑ **IS IN**: Band-size (88 pt) under the name.
- ⚑ **PSST BACK**: Also the widget pill (110 pt wide, 11 pt type); keep it short.

## Name and notifications (first launch)

| English | tr | es-MX (es-419) | de | ja | pt-BR |
|---|---|---|---|---|---|
| What do your people call you? | Seninkiler sana ne der? | ¿Cómo te dice tu gente? | Wie nennen dich deine Leute? | みんなからなんて呼ばれてる？ | Como sua galera te chama? |
| It's how you'll show up on their phone. | Onların telefonunda böyle görüneceksin. | Así aparecerás en su teléfono. | So erscheinst du auf ihrem Handy. | 相手のスマホにこう表示されます。 | É assim que você aparece no celular delas. |
| Only your people see it. Change it anytime in Settings. | Sadece seninkiler görür. Ayarlar'dan istediğin zaman değiştir. | Solo tu gente lo ve. Cámbialo cuando quieras en Ajustes. | Nur deine Leute sehen ihn. Ändern kannst du ihn jederzeit in den Einstellungen. | 見えるのはあなたの仲間だけ。設定でいつでも変更できます。 | Só sua galera vê. Mude quando quiser em Ajustes. |
| Someone sent you a Psst? | Biri sana Psst mi gönderdi? | ¿Alguien te mandó un Psst? | Hat dir jemand ein Psst geschickt? | 誰かからPsstが届いた？ | Alguém te mandou um Psst? |
| By continuing you agree to the  ⚑ | Devam ederek  | Al continuar, aceptas los  | Wenn du fortfährst, stimmst du den  | 続けると | Ao continuar, você aceita os  |
| Terms | Koşullar'ı | Términos | Nutzungsbedingungen | 利用規約 | Termos |
| . No bullying, no nasty doodles. |  kabul etmiş olursun. Zorbalık yok, çirkin karalama yok. | . Nada de bullying ni dibujitos feos. |  zu. Kein Mobbing, keine fiesen Kritzeleien. | に同意したことになります。いじめや嫌ならくがきはNGです。 | . Nada de bullying nem rabiscos maldosos. |
| You're offline. Try again once you're back online. | Çevrimdışısın. Tekrar bağlanınca yeniden dene. | Estás sin conexión. Inténtalo de nuevo cuando vuelvas a estar en línea. | Du bist offline. Versuch es nochmal, wenn du wieder online bist. | オフラインです。オンラインに戻ったらもう一度試してください。 | Você está offline. Tente de novo quando voltar a ficar online. |
| Couldn't save your name. Try again. | Adın kaydedilemedi. Tekrar dene. | No se pudo guardar tu nombre. Inténtalo de nuevo. | Dein Name konnte nicht gespeichert werden. Versuch es nochmal. | 名前を保存できませんでした。もう一度試してください。 | Não deu para salvar seu nome. Tente de novo. |
| Your people see the new name the next time their Psst refreshes. | Seninkiler yeni adını Psst'leri yenilendiğinde görür. | Tu gente verá el nombre nuevo cuando se actualice su Psst. | Deine Leute sehen den neuen Namen, sobald ihr Psst aktualisiert. | 新しい名前は、相手のPsstが更新されたときに表示されます。 | Sua galera vê o nome novo quando o Psst dela atualizar. |
| Your name | Adın | Tu nombre | Dein Name | あなたの名前 | Seu nome |
| Cancel | Vazgeç | Cancelar | Abbrechen | キャンセル | Cancelar |
| Save | Kaydet | Guardar | Sichern | 保存 | Salvar |
| Names can be 1 to 40 characters. | Ad 1 ile 40 karakter arasında olabilir. | El nombre puede tener de 1 a 40 caracteres. | Namen haben 1 bis 40 Zeichen. | 名前は1〜40文字です。 | O nome pode ter de 1 a 40 caracteres. |
| Shown on the other person's phone when you psst them. | Psst attığında karşı tarafın telefonunda görünür. | Aparece en el teléfono de la otra persona cuando le mandas un psst. | Erscheint auf dem Handy der anderen Person, wenn du ihr ein Psst schickst. | Psstしたとき、相手のスマホに表示されます。 | Aparece no celular da outra pessoa quando você manda um psst. |
| NAME | AD | NOMBRE | NAME | なまえ | NOME |
| Hear it when someone pssts you | Biri psst atınca duy | Entérate cuando alguien te mande un psst | Hör es, wenn dir jemand ein Psst schickt | Psstが届いたら音で知らせる | Ouça quando alguém te mandar um psst |
| Pssts also wait for you in the app, whatever you choose. | Ne seçersen seç, Psst'ler uygulamada da seni bekler. | Elijas lo que elijas, los Pssts también te esperan en la app. | Egal, was du wählst: Pssts warten auch in der App auf dich. | どちらを選んでも、Psstはアプリでも受け取れます。 | Seja qual for sua escolha, os Pssts também esperam por você no app. |
| Yes, notify me | Evet, haber ver | Sí, avísame | Ja, benachrichtige mich | はい、通知する | Sim, me avise |
| Pssts still wait for you in the app. | Psst'ler yine de uygulamada seni bekler. | Los Pssts te siguen esperando en la app. | Pssts warten trotzdem in der App auf dich. | Psstはアプリで受け取れます。 | Os Pssts continuam te esperando no app. |
| now | şimdi | ahora | jetzt | 今 | agora |
| Example notification: Mia, Psst. | Örnek bildirim: Mia, Psst. | Notificación de ejemplo: Mia, Psst. | Beispielmitteilung: Mia, Psst. | 通知の例：Mia、Psst。 | Notificação de exemplo: Mia, Psst. |
| Touch and hold it to psst back without opening Psst. | Psst'i açmadan geri psst atmak için basılı tut. | Mantenla presionada para responder con un psst sin abrir Psst. | Halte sie gedrückt, um zurückzupssten, ohne Psst zu öffnen. | 長押しすると、Psstを開かずにPsstを返せます。 | Toque e segure para mandar um psst de volta sem abrir o Psst. |

- ⚑ **By continuing you agree to the **: Three-piece sentence around the linked word Terms; each language is written so the pieces read as one sentence.

## Invite sheet (+)

| English | tr | es-MX (es-419) | de | ja | pt-BR |
|---|---|---|---|---|---|
| For someone new | Yeni biri için | Para alguien nuevo | Für jemand Neues | 新しい人へ | Para alguém novo |
| SEND AS A LINK | BAĞLANTI OLARAK GÖNDER | ENVIAR COMO ENLACE | ALS LINK SENDEN | リンクで送る | ENVIAR COMO LINK |
| Back | Geri | Atrás | Zurück | 戻る | Voltar |
| Getting your Psst ready… | Psst'in hazırlanıyor… | Preparando tu Psst… | Dein Psst wird vorbereitet … | Psstを準備中… | Preparando seu Psst… |
| Not on Psst yet? Your Psst is the invite. | Henüz Psst'te değil mi? Psst'in davetin olur. | ¿Aún no está en Psst? Tu Psst es la invitación. | Noch nicht bei Psst? Dein Psst ist die Einladung. | まだPsstを使っていない？あなたのPsstが招待状に。 | Ainda não tem Psst? Seu Psst é o convite. |
| NEW | YENİ | NUEVO | NEU | NEW | NOVO |
| Draw someone new ⚑ | Yeni birine çiz | Dibuja a alguien nuevo | Mal jemand Neuem was | 新しい人に描く | Desenhe pra alguém novo |
| Getting your doodle ready… | Karalaman hazırlanıyor… | Preparando tu dibujito… | Deine Kritzelei wird vorbereitet … | らくがきを準備中… | Preparando seu rabisco… |
| Draw them something ✎ They see it when they join. | Bir şey çiz ✎ Katılınca görürler. | Dibújale algo ✎ Lo verá al unirse. | Mal ihnen was ✎ Sie sehen es, wenn sie dabei sind. | 何か描こう ✎ 参加すると見られます。 | Desenhe algo ✎ A pessoa vê quando entrar. |
| Your doodle is waiting for them · expires %@ | Karalaman onları bekliyor · %@ tarihinde sona erer | Tu dibujito le está esperando · vence el %@ | Deine Kritzelei wartet auf sie · läuft am %@ ab | らくがきが待っています・%@まで | Seu rabisco está esperando · expira em %@ |
| Your Psst is waiting for them · expires %@ | Psst'in onları bekliyor · %@ tarihinde sona erer | Tu Psst le está esperando · vence el %@ | Dein Psst wartet auf sie · läuft am %@ ab | Psstが待っています・%@まで | Seu Psst está esperando · expira em %@ |
| Send a link to your friends | Arkadaşlarına bir bağlantı gönder | Envía un enlace a tus amigos | Schick deinen Freunden einen Link | 友だちにリンクを送る | Mande um link para seus amigos |
| YOUR CODE | KODUN | TU CÓDIGO | DEIN CODE | あなたのコード | SEU CÓDIGO |
| Invite code %@ | Davet kodu %@ | Código de invitación %@ | Einladungscode %@ | 招待コード %@ | Código de convite %@ |
| %@ · expires %@ | %1$@ · %2$@ tarihinde sona erer | %1$@ · vence el %2$@ | %1$@ · läuft am %2$@ ab | %1$@・%2$@まで | %1$@ · expira em %2$@ |
| Works for up to %lld people | En fazla %lld kişi için geçerli | Sirve para hasta %lld personas | Gilt für bis zu %lld Personen | 最大%lld人まで使えます | Vale para até %lld pessoas |
| Works once | Tek kullanımlık | Sirve una vez | Gilt einmal | 1回だけ使えます | Vale uma vez |
| %lld of %lld joined | %1$lld / %2$lld katıldı | Se unieron %1$lld de %2$lld | %1$lld von %2$lld dabei | %2$lld人中%1$lld人が参加 | %1$lld de %2$lld entraram |
| one: %lld day left / other: %lld days left | %lld gün kaldı | one: Queda %lld día / other: Quedan %lld días | one: Noch %lld Tag / other: Noch %lld Tage | 残り%lld日 | one: Falta %lld dia / other: Faltam %lld dias |
| Share again | Tekrar paylaş | Compartir de nuevo | Nochmal teilen | もう一度シェア | Compartilhar de novo |
| Share invite | Daveti paylaş | Compartir invitación | Einladung teilen | 招待をシェア | Compartilhar convite |
| That's a lot of invites today. Try again tomorrow. | Bugün epey davet oldu. Yarın tekrar dene. | Son muchas invitaciones por hoy. Inténtalo mañana. | Heute schon viele Einladungen. Versuch es morgen nochmal. | 今日は招待が多すぎます。また明日どうぞ。 | Muitos convites por hoje. Tente amanhã. |
| Couldn't get your Psst ready. Try again. | Psst'in hazırlanamadı. Tekrar dene. | No se pudo preparar tu Psst. Inténtalo de nuevo. | Dein Psst konnte nicht vorbereitet werden. Versuch es nochmal. | Psstを準備できませんでした。もう一度試してください。 | Não deu para preparar seu Psst. Tente de novo. |
| Couldn't send that drawing. Draw another? | Bu çizim gönderilemedi. Yenisini çizer misin? | No se pudo enviar ese dibujo. ¿Dibujas otro? | Die Zeichnung ging nicht raus. Noch eine malen? | その絵は送れませんでした。もう一枚描きますか？ | Não deu para enviar esse desenho. Desenha outro? |
| Couldn't get your doodle ready. Try again. | Karalaman hazırlanamadı. Tekrar dene. | No se pudo preparar tu dibujito. Inténtalo de nuevo. | Deine Kritzelei konnte nicht vorbereitet werden. Versuch es nochmal. | らくがきを準備できませんでした。もう一度試してください。 | Não deu para preparar seu rabisco. Tente de novo. |
| You have 5 open invites. Wait for one to be used or expire. | 5 açık davetin var. Biri kullanılana ya da süresi dolana kadar bekle. | Tienes 5 invitaciones abiertas. Espera a que se use o venza una. | Du hast 5 offene Einladungen. Warte, bis eine genutzt wird oder abläuft. | 未使用の招待が5件あります。どれかが使われるか期限切れになるまでお待ちください。 | Você tem 5 convites abertos. Espere um ser usado ou expirar. |
| Couldn't make an invite. Try again. | Davet oluşturulamadı. Tekrar dene. | No se pudo crear una invitación. Inténtalo de nuevo. | Einladung konnte nicht erstellt werden. Versuch es nochmal. | 招待を作成できませんでした。もう一度試してください。 | Não deu para criar um convite. Tente de novo. |
| THEIR CODE | ONLARIN KODU | SU CÓDIGO | IHR CODE | 相手のコード | CÓDIGO DELES |
| Invite code | Davet kodu | Código de invitación | Einladungscode | 招待コード | Código de convite |
| them | o kişi | esa persona | die Person | 相手 | essa pessoa |
| Connect with %@ | %@ ile bağlan | Conectar con %@ | Mit %@ verbinden | %@とつながる | Conectar com %@ |
| Check code | Kodu kontrol et | Revisar código | Code prüfen | コードを確認 | Verificar código |
| %@ invited you. | %@ seni davet etti. | %@ te invitó. | %@ hat dich eingeladen. | %@から招待が届きました。 | %@ te convidou. |
| This is your own invite. Share it with someone else. | Bu senin kendi davetin. Başka biriyle paylaş. | Esta es tu propia invitación. Compártela con alguien más. | Das ist deine eigene Einladung. Teile sie mit jemand anderem. | これはあなた自身の招待です。ほかの人にシェアしてください。 | Este é o seu próprio convite. Compartilhe com outra pessoa. |
| This invite has no places left. Ask for a new one. | Bu davette yer kalmadı. Yenisini iste. | Esta invitación ya no tiene lugares. Pide una nueva. | Diese Einladung ist voll. Frag nach einer neuen. | この招待は満員です。新しい招待をもらってください。 | Este convite não tem mais vagas. Peça um novo. |
| You're already connected with %@. | %@ ile zaten bağlısın. | Ya estás conectado con %@. | Du bist schon mit %@ verbunden. | %@とはもうつながっています。 | Você já está conectado com %@. |
| This invite was cancelled. Ask for a new one. | Bu davet iptal edildi. Yenisini iste. | Esta invitación se canceló. Pide una nueva. | Diese Einladung wurde zurückgezogen. Frag nach einer neuen. | この招待はキャンセルされました。新しい招待をもらってください。 | Este convite foi cancelado. Peça um novo. |
| This invite has expired. Ask for a new one. | Bu davetin süresi doldu. Yenisini iste. | Esta invitación venció. Pide una nueva. | Diese Einladung ist abgelaufen. Frag nach einer neuen. | この招待は期限切れです。新しい招待をもらってください。 | Este convite expirou. Peça um novo. |
| Hmm, that code doesn't match an invite. Check it and try again. | Hmm, bu kod bir davetle eşleşmiyor. Kontrol edip tekrar dene. | Mmm, ese código no coincide con ninguna invitación. Revísalo e inténtalo de nuevo. | Hm, der Code passt zu keiner Einladung. Prüf ihn und versuch es nochmal. | うーん、そのコードに合う招待がありません。確認してもう一度どうぞ。 | Hmm, esse código não bate com nenhum convite. Confira e tente de novo. |
| Couldn't check that code. Try again. | Kod kontrol edilemedi. Tekrar dene. | No se pudo revisar ese código. Inténtalo de nuevo. | Der Code konnte nicht geprüft werden. Versuch es nochmal. | コードを確認できませんでした。もう一度試してください。 | Não deu para verificar esse código. Tente de novo. |
| Couldn't connect. Try again. | Bağlanılamadı. Tekrar dene. | No se pudo conectar. Inténtalo de nuevo. | Verbindung fehlgeschlagen. Versuch es nochmal. | つながれませんでした。もう一度試してください。 | Não deu para conectar. Tente de novo. |
| I pssted you. Open it to see, and psst me back. ⚑ | Sana psst attım. Aç da gör, sen de bana psst at. | Te mandé un psst. Ábrelo para verlo y mándame uno de vuelta. | Ich hab dir ein Psst geschickt. Mach es auf und psst zurück. | Psstしたよ。開いて見てね、Psstも返してね。 | Te mandei um psst. Abre pra ver e me manda um de volta. |
| I drew you something. Open it to see, and psst me back. | Sana bir şey çizdim. Aç da gör, sen de bana psst at. | Te dibujé algo. Ábrelo para verlo y mándame un psst. | Ich hab dir was gemalt. Mach es auf und psst zurück. | 何か描いたよ。開いて見てね、Psstも返してね。 | Desenhei algo pra você. Abre pra ver e me manda um psst. |
| Join our Psst? One tap says thinking of you. ⚑ | Psst'imize katılır mısın? Tek dokunuş: aklımdasın. | ¿Te unes a nuestro Psst? Un toque dice que piensas en alguien. | Kommst du zu unserem Psst? Ein Tipp sagt: Ich denk an dich. | Psstに参加しない？ワンタップで「想ってるよ」が届きます。 | Entra no nosso Psst? Um toque diz que você está pensando na pessoa. |
| Show QR code | QR kodu göster | Mostrar código QR | QR-Code zeigen | QRコードを表示 | Mostrar QR code |
| Shows a code they can scan with their camera | Kameralarıyla tarayabilecekleri bir kod gösterir | Muestra un código que pueden escanear con la cámara | Zeigt einen Code, den sie mit der Kamera scannen können | カメラで読み取れるコードを表示します | Mostra um código que a pessoa pode escanear com a câmera |
| SCAN TO JOIN | KATILMAK İÇİN TARA | ESCANEA PARA UNIRTE | SCANNEN ZUM MITMACHEN | スキャンして参加 | ESCANEIE PARA ENTRAR |
| Point your camera here to psst | Psst atmak için kameranı buraya tut | Apunta tu cámara aquí para mandar un psst | Halt deine Kamera hierher, um zu pssten | ここにカメラを向けてPsst | Aponte a câmera aqui para mandar psst |
| Point your camera here to psst with %@ | %@ ile psst'leşmek için kameranı buraya tut | Apunta tu cámara aquí para mandarte psst con %@ | Halt deine Kamera hierher, um mit %@ zu pssten | ここにカメラを向けて%@とPsst | Aponte a câmera aqui para trocar psst com %@ |
| QR code for your invite link | Davet bağlantının QR kodu | Código QR de tu enlace de invitación | QR-Code für deinen Einladungslink | 招待リンクのQRコード | QR code do seu link de convite |
| Done | Bitti | Listo | Fertig | 完了 | OK |
| Hear it when they psst back? | Psst'e karşılık gelince duymak ister misin? | ¿Quieres enterarte cuando te respondan? | Hören, wenn sie zurückpssten? | Psstが返ってきたら知りたい？ | Quer ouvir quando a pessoa responder? |
| Turn on notifications and you'll know the moment they join and psst you. | Bildirimleri aç, katılıp sana psst attıkları an haberin olsun. | Activa las notificaciones y sabrás en cuanto se una y te mande un psst. | Schalte Mitteilungen ein, dann weißt du sofort, wenn sie beitreten und dir ein Psst schicken. | 通知をオンにすると、相手が参加してPsstした瞬間にわかります。 | Ative as notificações e saiba na hora em que a pessoa entrar e te mandar um psst. |
| TURN ON | AÇ | ACTIVAR | EINSCHALTEN | オンにする | ATIVAR |

- ⚑ **Draw someone new**: Band title (30 pt, one line). German is long; check on an iPhone SE.
- ⚑ **I pssted you. Open it to see, and psst me back.**: Sent to friends from the share sheet, in the sender's language.
- ⚑ **Join our Psst? One tap says thinking of you.**: The shared group message; " (code K7QX4MPA)" is added after it in English in every language, because pasting finds the code after the word "code".

## Super Psst card

| English | tr | es-MX (es-419) | de | ja | pt-BR |
|---|---|---|---|---|---|
| %@ ISN'T HERE ANY MORE | %@ ARTIK BURADA DEĞİL | %@ YA NO ESTÁ AQUÍ | %@ IST NICHT MEHR DA | %@はもういません | %@ NÃO ESTÁ MAIS AQUI |
| %@ isn't here any more | %@ artık burada değil | %@ ya no está aquí | %@ ist nicht mehr da | %@はもういません | %@ não está mais aqui |
| They left or removed the connection. Your Super Psst wasn't used. | Ayrıldı ya da bağlantıyı kaldırdı. Super Psst'in harcanmadı. | Se fue o quitó la conexión. Tu Super Psst no se usó. | Die Person ist weg oder hat die Verbindung entfernt. Dein Super Psst wurde nicht verbraucht. | 相手が退出したか、つながりを解除しました。Super Psstは使われていません。 | A pessoa saiu ou removeu a conexão. Seu Super Psst não foi usado. |
| Used for today | Bugünkü kullanıldı | Ya usaste el de hoy | Für heute verbraucht | 今日の分は使用済み | Já usado hoje |
| Pssting, replies and invites are always free. | Psst atmak, yanıtlar ve davetler her zaman ücretsiz. | Mandar psst, responder e invitar siempre es gratis. | Pssten, Antworten und Einladungen sind immer kostenlos. | Psst、返信、招待はいつでも無料です。 | Mandar psst, responder e convidar é sempre grátis. |
| SENT | GİTTİ | ENVIADO | GESENDET | 送信済み | ENVIADO |
| SUPER PSST | SUPER PSST | SUPER PSST | SUPER PSST | SUPER PSST | SUPER PSST |
| Waiting for approval. Psst+ unlocks when it's approved. | Onay bekleniyor. Onaylanınca Psst+ açılır. | Esperando aprobación. Psst+ se desbloquea al aprobarse. | Wartet auf Freigabe. Psst+ wird nach der Freigabe freigeschaltet. | 承認待ちです。承認されるとPsst+が使えます。 | Aguardando aprovação. O Psst+ libera quando for aprovado. |
| for %@ | %@ için | para %@ | für %@ | %@へ | para %@ |
| Double whisper. | Çift fısıltı. | Doble susurro. | Doppeltes Flüstern. | ダブルのささやき。 | Sussurro duplo. |
| 1 available today | Bugün 1 hakkın var | 1 disponible hoy | Heute 1 verfügbar | 今日あと1回 | 1 disponível hoje |
| Unlimited Super Pssts | Sınırsız Super Psst | Super Pssts ilimitados | Unbegrenzt Super Pssts | Super Psst無制限 | Super Pssts ilimitados |
| With Psst+. Thank you. | Psst+ ile. Teşekkürler. | Con Psst+. Gracias. | Mit Psst+. Danke! | Psst+で。ありがとう！ | Com Psst+. Obrigado. |
| Checking Psst+… | Psst+ kontrol ediliyor… | Revisando Psst+… | Psst+ wird geprüft … | Psst+を確認中… | Verificando Psst+… |
| Checking today's Super Psst… | Bugünkü Super Psst kontrol ediliyor… | Revisando el Super Psst de hoy… | Das heutige Super Psst wird geprüft … | 今日のSuper Psstを確認中… | Verificando o Super Psst de hoje… |
| You're offline | Çevrimdışısın | Estás sin conexión | Du bist offline | オフラインです | Você está offline |
| Super Psst needs a connection. Nothing was sent. | Super Psst için bağlantı gerekir. Hiçbir şey gönderilmedi. | Super Psst necesita conexión. No se envió nada. | Super Psst braucht eine Verbindung. Es wurde nichts gesendet. | Super Psstには接続が必要です。何も送信されていません。 | O Super Psst precisa de conexão. Nada foi enviado. |
| Couldn't reach Psst | Psst'e ulaşılamadı | No se pudo conectar con Psst | Psst ist nicht erreichbar | Psstにつながりません | Não deu para falar com o Psst |
| Try again. | Tekrar dene. | Inténtalo de nuevo. | Versuch es nochmal. | もう一度試してください。 | Tente de novo. |
| Closing… | Kapanıyor… | Cerrando… | Wird geschlossen … | 閉じています… | Fechando… |
| Didn't make it | Ulaşmadı | No llegó | Kam nicht an | 届きませんでした | Não chegou |
| Trying again won't use another Super Psst. | Tekrar denemek başka bir Super Psst harcamaz. | Reintentar no usa otro Super Psst. | Nochmal versuchen verbraucht kein weiteres Super Psst. | 再送しても、Super Psstは追加で使われません。 | Tentar de novo não usa outro Super Psst. |
| Your last Psst to %@ didn't make it | %@ kişisine son Psst'in ulaşmadı | Tu último Psst a %@ no llegó | Dein letztes Psst an %@ kam nicht an | %@への前回のPsstが届いていません | Seu último Psst para %@ não chegou |
| Send that one first, then your Super Psst. | Önce onu gönder, sonra Super Psst'ini. | Envía ese primero y luego tu Super Psst. | Schick erst das, dann dein Super Psst. | 先にそちらを送ってから、Super Psstをどうぞ。 | Envie esse primeiro, depois seu Super Psst. |
| A little breather | Kısa bir mola | Un respiro | Kurze Verschnaufpause | ちょっとひと休み | Uma pausinha |
| You've pssted %@ a lot this minute. | Bu dakika %@ kişisine çok psst attın. | Le mandaste muchos psst a %@ en este minuto. | Du hast %@ in dieser Minute oft gepsstet. | この1分で%@にたくさんPsstしました。 | Você mandou muito psst para %@ neste minuto. |
| Your word, unlimited Super Pssts, whisper sounds and widgets. | Kelimen, sınırsız Super Psst, fısıltı sesleri ve widget'lar. | Tu palabra, Super Pssts ilimitados, sonidos de susurro y widgets. | Dein Wort, unbegrenzt Super Pssts, Flüstertöne und Widgets. | あなたの言葉、Super Psst無制限、ささやきサウンド、ウィジェット。 | Sua palavra, Super Pssts ilimitados, sons de sussurro e widgets. |
| One purchase. Yours for good. No subscription. | Tek satın alma. Sonsuza dek senin. Abonelik yok. | Un solo pago. Tuyo para siempre. Sin suscripción. | Einmal kaufen. Für immer deins. Kein Abo. | 1回の購入でずっと使えます。サブスクなし。 | Uma compra. Seu para sempre. Sem assinatura. |
| Couldn't confirm Psst+ just now. | Psst+ şu an doğrulanamadı. | No se pudo confirmar Psst+ ahora. | Psst+ konnte gerade nicht bestätigt werden. | 今はPsst+を確認できませんでした。 | Não deu para confirmar o Psst+ agora. |
| Today's free Super Psst still works. Unlimited comes back once Psst+ is confirmed. | Bugünkü ücretsiz Super Psst yine çalışır. Psst+ doğrulanınca sınırsız geri gelir. | El Super Psst gratis de hoy sigue funcionando. Lo ilimitado vuelve cuando se confirme Psst+. | Das kostenlose Super Psst von heute geht trotzdem. Unbegrenzt kommt zurück, sobald Psst+ bestätigt ist. | 今日の無料Super Psstは使えます。Psst+が確認されると無制限に戻ります。 | O Super Psst grátis de hoje ainda funciona. O ilimitado volta quando o Psst+ for confirmado. |
| Unlimited comes back once Psst+ is confirmed. | Psst+ doğrulanınca sınırsız geri gelir. | Lo ilimitado vuelve cuando se confirme Psst+. | Unbegrenzt kommt zurück, sobald Psst+ bestätigt ist. | Psst+が確認されると無制限に戻ります。 | O ilimitado volta quando o Psst+ for confirmado. |
| Restore purchase | Satın alımı geri yükle | Restaurar compra | Kauf wiederherstellen | 購入を復元 | Restaurar compra |
| Their sound settings still apply. | Onların ses ayarları yine geçerli. | Su configuración de sonido sigue aplicando. | Ihre Toneinstellungen gelten weiterhin. | 相手のサウンド設定が適用されます。 | As configurações de som da pessoa continuam valendo. |
| %lld h %lld m | %1$lld sa %2$lld dk | %1$lld h %2$lld min | %1$lld Std. %2$lld Min. | %1$lld時間%2$lld分 | %1$lld h %2$lld min |
| %lld m | %lld dk | %lld min | %lld Min. | %lld分 | %lld min |
| Next free one at %@ · in %@ | Sıradaki ücretsiz: %1$@ · %2$@ sonra | El siguiente gratis a las %1$@ · en %2$@ | Nächstes kostenloses um %1$@ · in %2$@ | 次の無料は%1$@・あと%2$@ | O próximo grátis às %1$@ · em %2$@ |
| Unlimited with Psst+ | Psst+ ile sınırsız | Ilimitado con Psst+ | Unbegrenzt mit Psst+ | Psst+で無制限 | Ilimitado com Psst+ |
| SEND SUPER PSST | SUPER PSST GÖNDER | ENVIAR SUPER PSST | SUPER PSST SENDEN | SUPER PSSTを送る | ENVIAR SUPER PSST |
| Send Super Psst | Super Psst gönder | Enviar Super Psst | Super Psst senden | Super Psstを送る | Enviar Super Psst |
| Unlock Psst+ | Psst+ kilidini aç | Desbloquear Psst+ | Psst+ freischalten | Psst+をアンロック | Desbloquear Psst+ |
| Send %@ a Psst | %@ kişisine Psst gönder | Enviarle un Psst a %@ | %@ ein Psst senden | %@にPsstを送る | Enviar um Psst para %@ |
| TRY AGAIN | TEKRAR DENE | REINTENTAR | NOCHMAL | もう一度 | TENTAR DE NOVO |
| SENDING… | GÖNDERİLİYOR… | ENVIANDO… | WIRD GESENDET … | 送信中… | ENVIANDO… |
| Sending | Gönderiliyor | Enviando | Wird gesendet | 送信中 | Enviando |
| SUPER PSST SENT | SUPER PSST GİTTİ | SUPER PSST ENVIADO | SUPER PSST GESENDET | SUPER PSST送信済み | SUPER PSST ENVIADO |
| Super Psst sent | Super Psst gönderildi | Super Psst enviado | Super Psst gesendet | Super Psstを送信しました | Super Psst enviado |
| RETRY THAT PSST | O PSST'İ TEKRAR DENE | REINTENTAR ESE PSST | DAS PSST NOCHMAL | そのPSSTを再送 | TENTAR ESSE PSST DE NOVO |
| Retry that Psst | O Psst'i tekrar dene | Reintentar ese Psst | Das Psst nochmal senden | そのPsstを再送 | Tentar esse Psst de novo |
| TRY AGAIN IN %@ | %@ SONRA TEKRAR DENE | REINTENTA EN %@ | NOCHMAL IN %@ | %@後にもう一度 | TENTE DE NOVO EM %@ |
| Try again in %lld seconds | %lld saniye sonra tekrar dene | one: Reintenta en %lld segundo / other: Reintenta en %lld segundos | one: Nochmal in %lld Sekunde / other: Nochmal in %lld Sekunden | %lld秒後にもう一度 | one: Tente de novo em %lld segundo / other: Tente de novo em %lld segundos |
| UNLOCK PSST+ · %@ | PSST+ KİLİDİNİ AÇ · %@ | DESBLOQUEAR PSST+ · %@ | PSST+ FREISCHALTEN · %@ | PSST+をアンロック・%@ | DESBLOQUEAR PSST+ · %@ |
| UNLOCK PSST+ | PSST+ KİLİDİNİ AÇ | DESBLOQUEAR PSST+ | PSST+ FREISCHALTEN | PSST+をアンロック | DESBLOQUEAR PSST+ |

## Weekly recap and Share my week

| English | tr | es-MX (es-419) | de | ja | pt-BR |
|---|---|---|---|---|---|
| YOUR WEEK | HAFTAN | TU SEMANA | DEINE WOCHE | 今週のまとめ | SUA SEMANA |
| Your week | Haftan | Tu semana | Deine Woche | 今週のまとめ | Sua semana |
| SHARE MY WEEK | HAFTAMI PAYLAŞ | COMPARTIR MI SEMANA | MEINE WOCHE TEILEN | 今週をシェア | COMPARTILHAR MINHA SEMANA |
| Share my week | Haftamı paylaş | Compartir mi semana | Meine Woche teilen | 今週をシェア | Compartilhar minha semana |
| Shares a picture of your week. Your #1 shows as an initial only. | Haftanın bir görselini paylaşır. 1 numaran sadece baş harfiyle görünür. | Comparte una imagen de tu semana. Tu #1 aparece solo con su inicial. | Teilt ein Bild deiner Woche. Deine Nr. 1 erscheint nur als Initiale. | 今週の画像をシェアします。1位の人はイニシャルだけ表示されます。 | Compartilha uma imagem da sua semana. Seu nº 1 aparece só com a inicial. |
| Psst %@ | Psst at: %@ | Psst a %@ | Psst an %@ | %@にPsst | Psst para %@ |
| No Pssts this week yet. | Bu hafta henüz Psst yok. | Aún no hay Pssts esta semana. | Diese Woche noch keine Pssts. | 今週はまだPsstがありません。 | Nenhum Psst nesta semana ainda. |
| 1 PSST | 1 PSST | 1 PSST | 1 PSST | 1 PSST | 1 PSST |
| %lld PSSTS | %lld PSST | %lld PSSTS | %lld PSSTS | %lld PSST | %lld PSSTS |
| 1 Psst | 1 Psst | 1 Psst | 1 Psst | 1 Psst | 1 Psst |
| %lld Pssts | %lld Psst | %lld Pssts | %lld Pssts | %lld Psst | %lld Pssts |
| %lld sent · %lld received | %1$lld gönderilen · %2$lld alınan | %1$lld enviados · %2$lld recibidos | %1$lld gesendet · %2$lld empfangen | 送信%1$lld・受信%2$lld | %1$lld enviados · %2$lld recebidos |
| YOUR #1 · STILL | 1 NUMARAN · HÂLÂ | TU #1 · SIGUE | DEINE NR. 1 · IMMER NOCH | あなたの1位・継続中 | SEU Nº 1 · AINDA |
| YOUR #1 | 1 NUMARAN | TU #1 | DEINE NR. 1 | あなたの1位 | SEU Nº 1 |
| 1 Psst this week | Bu hafta 1 Psst | 1 Psst esta semana | 1 Psst diese Woche | 今週1 Psst | 1 Psst nesta semana |
| %lld Pssts this week | Bu hafta %lld Psst | %lld Pssts esta semana | %lld Pssts diese Woche | 今週%lld Psst | %lld Pssts nesta semana |
| LONGEST STREAK | EN UZUN SERİ | RACHA MÁS LARGA | LÄNGSTE SERIE | 最長の連続記録 | MAIOR SEQUÊNCIA |
| %lld DAYS | %lld GÜN | one: %lld DÍA / other: %lld DÍAS | one: %lld TAG / other: %lld TAGE | %lld日 | one: %lld DIA / other: %lld DIAS |
| %lld days | %lld gün | one: %lld día / other: %lld días | one: %lld Tag / other: %lld Tage | %lld日 | one: %lld dia / other: %lld dias |
| with %@ · still going | %@ ile · devam ediyor | con %@ · sigue | mit %@ · läuft noch | %@と・継続中 | com %@ · ainda valendo |
| Couldn't load your week. Try again. | Haftan yüklenemedi. Tekrar dene. | No se pudo cargar tu semana. Inténtalo de nuevo. | Deine Woche konnte nicht geladen werden. Versuch es nochmal. | 今週のまとめを読み込めませんでした。もう一度試してください。 | Não deu para carregar sua semana. Tente de novo. |
| MY WEEK ON PSST | PSST'TE HAFTAM | MI SEMANA EN PSST | MEINE WOCHE AUF PSST | PSSTでの今週 | MINHA SEMANA NO PSST |
| Pssts | Psst | Pssts | Pssts | Psst | Pssts |
| MY #1 | 1 NUMARAM | MI #1 | MEINE NR. 1 | 私の1位 | MEU Nº 1 |
| one: 🔥 %lld day / other: 🔥 %lld days | 🔥 %lld gün | one: 🔥 %lld día / other: 🔥 %lld días | one: 🔥 %lld Tag / other: 🔥 %lld Tage | 🔥 %lld日 | one: 🔥 %lld dia / other: 🔥 %lld dias |

## Activity, What's new, tips and streak saver

| English | tr | es-MX (es-419) | de | ja | pt-BR |
|---|---|---|---|---|---|
| Your Psst activity | Psst etkinliğin | Tu actividad en Psst | Deine Psst-Aktivität | あなたのPsstアクティビティ | Sua atividade no Psst |
| Sent to | Gönderilen | Enviados a | Gesendet an | 送った相手 | Enviados para |
| Received from | Alınan | Recibidos de | Empfangen von | もらった相手 | Recebidos de |
| Both | İkisi | Ambos | Beides | 両方 | Ambos |
| Most sent to | En çok gönderdiğin | A quien más le mandas | Am meisten gesendet an | よく送る相手 | Para quem você mais manda |
| Most received from | En çok aldığın | De quien más recibes | Am meisten empfangen von | よくもらう相手 | De quem você mais recebe |
| Most exchanged with | En çok karşılıklı | Con quien más intercambias | Am meisten ausgetauscht mit | よくやりとりする相手 | Com quem você mais troca |
| Loading activity | Etkinlik yükleniyor | Cargando actividad | Aktivität wird geladen | アクティビティを読み込み中 | Carregando atividade |
| Couldn't load activity. Try again. | Etkinlik yüklenemedi. Tekrar dene. | No se pudo cargar la actividad. Inténtalo de nuevo. | Aktivität konnte nicht geladen werden. Versuch es nochmal. | アクティビティを読み込めませんでした。もう一度試してください。 | Não deu para carregar a atividade. Tente de novo. |
| No Pssts yet. Your leaderboard starts with your first one. | Henüz Psst yok. Sıralaman ilk Psst'inle başlar. | Aún no hay Pssts. Tu ranking empieza con el primero. | Noch keine Pssts. Deine Bestenliste startet mit dem ersten. | まだPsstがありません。最初のPsstからランキングが始まります。 | Nenhum Psst ainda. Seu ranking começa com o primeiro. |
| Only you see this. Super Pssts count too. | Bunu sadece sen görürsün. Super Psst'ler de sayılır. | Solo tú lo ves. Los Super Pssts también cuentan. | Nur du siehst das. Super Pssts zählen mit. | これはあなたにしか見えません。Super Psstも数に入ります。 | Só você vê isso. Super Pssts também contam. |
| Rank by | Sırala | Ordenar por | Sortieren nach | 並べ替え | Ordenar por |
| Number %lld, %@, %lld | %1$lld. sıra, %2$@, %3$lld | Número %1$lld, %2$@, %3$lld | Platz %1$lld, %2$@, %3$lld | %1$lld位、%2$@、%3$lld | Número %1$lld, %2$@, %3$lld |
| A little more mischief | Biraz daha yaramazlık | Un poco más de travesura | Ein bisschen mehr Unfug | ちょっとだけいたずらを | Um pouco mais de travessura |
| Make one count | Bir tanesi özel olsun | Que uno cuente | Mach eins besonders | ここぞの1回を | Faça um valer |
| Tap the cat on a band for Super Psst. One a day, unlimited with Psst+. | Super Psst için bir şeritteki kediye dokun. Günde bir tane, Psst+ ile sınırsız. | Toca el gato de una franja para un Super Psst. Uno al día, ilimitados con Psst+. | Tippe auf die Katze in einem Streifen für Super Psst. Eins pro Tag, unbegrenzt mit Psst+. | 帯のネコをタップでSuper Psst。1日1回、Psst+なら無制限。 | Toque no gato de uma faixa para um Super Psst. Um por dia, ilimitado com Psst+. |
| Your activity | Etkinliğin | Tu actividad | Deine Aktivität | アクティビティ | Sua atividade |
| Who you psst most, and who pssts you, in Settings. Only you see it. | En çok kime psst attığın ve kimin sana attığı Ayarlar'da. Sadece sen görürsün. | A quién le mandas más psst y quién a ti, en Ajustes. Solo tú lo ves. | Wem du am meisten psstest und wer dir, in den Einstellungen. Nur du siehst es. | よくPsstする相手、よくPsstしてくれる相手を設定で。あなたにしか見えません。 | Para quem você mais manda psst e quem mais te manda, em Ajustes. Só você vê. |
| Know when | Ne zaman olduğunu bil | Sabe cuándo | Wisse, wann | いつかがわかる | Saiba quando |
| Each band shows your latest exchange and when it was. | Her şerit son karşılıklı Psst'inizi ve zamanını gösterir. | Cada franja muestra su último intercambio y cuándo fue. | Jeder Streifen zeigt euren letzten Austausch und wann er war. | 各帯に、最後のやりとりとその時間が表示されます。 | Cada faixa mostra a última troca e quando foi. |
| New in Psst | Psst'te yeni | Novedades en Psst | Neu in Psst | Psstの新機能 | Novidades no Psst |
| Your #1 person on your Home Screen | 1 numaran Ana Ekran'ında | Tu persona #1 en tu pantalla de inicio | Deine Nr. 1 auf deinem Home-Bildschirm | 1位の人をホーム画面に | Sua pessoa nº 1 na Tela de Início |
| Free: when they last pssted you and your streak. Touch and hold your Home Screen to add it. | Ücretsiz: sana en son ne zaman psst attığı ve serin. Eklemek için Ana Ekran'a basılı tut. | Gratis: cuándo te mandó su último psst y su racha. Mantén presionada tu pantalla de inicio para agregarlo. | Kostenlos: wann sie dir zuletzt ein Psst geschickt haben und eure Serie. Halte deinen Home-Bildschirm gedrückt, um es hinzuzufügen. | 無料：最後にPsstしてくれた時間と連続記録。ホーム画面を長押しして追加。 | Grátis: quando a pessoa te mandou o último psst e a sequência de vocês. Toque e segure a Tela de Início para adicionar. |
| Redeem a code | Kod kullan | Canjear un código | Code einlösen | コードを使う | Resgatar um código |
| Got a Psst+ code? It's in Psst+ under Restore. | Psst+ kodun mu var? Psst+'ta Geri Yükle'nin altında. | ¿Tienes un código de Psst+? Está en Psst+, debajo de Restaurar. | Du hast einen Psst+-Code? Er steht in Psst+ unter „Wiederherstellen“. | Psst+のコードがある？Psst+の「復元」の下にあります。 | Tem um código do Psst+? Fica no Psst+, embaixo de Restaurar. |
| Put %@ on your Home Screen | %@ Ana Ekran'ında olsun | Pon a %@ en tu pantalla de inicio | Hol dir %@ auf den Home-Bildschirm | %@をホーム画面に | Coloque %@ na sua Tela de Início |
| Free. Touch and hold your Home Screen, tap Edit, then Add Widget and pick Psst. ⚑ | Ücretsiz. Ana Ekran'a basılı tut, Düzenle'ye, sonra Widget Ekle'ye dokun ve Psst'i seç. | Gratis. Mantén presionada la pantalla de inicio, toca Editar, luego Agregar widget y elige Psst. | Kostenlos. Halte den Home-Bildschirm gedrückt, tippe auf „Bearbeiten“, dann „Widget hinzufügen“ und wähle Psst. | 無料。ホーム画面を長押しして「編集」→「ウィジェットを追加」でPsstを選んでください。 | Grátis. Toque e segure a Tela de Início, toque em Editar, depois Adicionar Widget e escolha Psst. |
| Tap anywhere to close | Kapatmak için herhangi bir yere dokun | Toca donde sea para cerrar | Tippe irgendwo zum Schließen | どこかをタップして閉じる | Toque em qualquer lugar para fechar |
| Tip: put %@ on your Home Screen. Free. Touch and hold your Home Screen, tap Edit, then Add Widget and pick Psst. | İpucu: %@ Ana Ekran'ında olsun. Ücretsiz. Ana Ekran'a basılı tut, Düzenle'ye, sonra Widget Ekle'ye dokun ve Psst'i seç. | Consejo: pon a %@ en tu pantalla de inicio. Gratis. Mantén presionada la pantalla de inicio, toca Editar, luego Agregar widget y elige Psst. | Tipp: Hol dir %@ auf den Home-Bildschirm. Kostenlos. Halte den Home-Bildschirm gedrückt, tippe auf „Bearbeiten“, dann „Widget hinzufügen“ und wähle Psst. | ヒント：%@をホーム画面に。無料です。ホーム画面を長押しして「編集」→「ウィジェットを追加」でPsstを選んでください。 | Dica: coloque %@ na sua Tela de Início. Grátis. Toque e segure a Tela de Início, toque em Editar, depois Adicionar Widget e escolha Psst. |
| Keep it going? | Devam etsin mi? | ¿La mantenemos? | Dranbleiben? | 続けたい？ | Vamos manter? |
| Get one reminder at 8 PM if your streak with %@ is about to go out. Never more than one a day. | %@ ile serin bitmek üzereyse saat 20:00'de tek bir hatırlatma al. Günde birden fazla asla. | Recibe un recordatorio a las 8 p. m. si tu racha con %@ está por apagarse. Nunca más de uno al día. | Bekomm um 20 Uhr eine Erinnerung, wenn deine Serie mit %@ gleich abreißt. Nie mehr als eine am Tag. | %@との連続記録が途切れそうなとき、20時に1回だけお知らせします。1日1回まで。 | Receba um lembrete às 20h se sua sequência com %@ estiver para acabar. Nunca mais de um por dia. |
| Couldn't turn it on. Try again. | Açılamadı. Tekrar dene. | No se pudo activar. Inténtalo de nuevo. | Konnte nicht eingeschaltet werden. Versuch es nochmal. | オンにできませんでした。もう一度試してください。 | Não deu para ativar. Tente de novo. |
| REMIND ME | HATIRLAT | RECUÉRDAME | ERINNERE MICH | お知らせする | ME LEMBRE |
| Remind me | Hatırlat | Recuérdame | Erinnere mich | お知らせする | Me lembre |
| No thanks | Gerek yok | No, gracias | Nein, danke | いいえ | Não, obrigado |

- ⚑ **Free. Touch and hold your Home Screen, tap Edit, then Add Widget and pick Psst.**: iOS button names (Edit, Add Widget) should match iOS in each language; worth a check on a device.

## Settings, people and manage

| English | tr | es-MX (es-419) | de | ja | pt-BR |
|---|---|---|---|---|---|
| Weekly recap | Haftalık özet | Resumen semanal | Wochenrückblick | 週間まとめ | Resumo semanal |
| Off | Kapalı | No | Aus | オフ | Desativado |
| On | Açık | Sí | Ein | オン | Ativado |
| Streak saver | Seri koruyucu | Salvarrachas | Serien-Retter | 連続記録セーバー | Salva-sequência |
| People | Kişiler | Personas | Leute | メンバー | Pessoas |
| Notifications | Bildirimler | Notificaciones | Mitteilungen | 通知 | Notificações |
| Quiet | Sessiz | Silencioso | Leise | サイレント | Silencioso |
| Unlocked | Açık | Desbloqueado | Freigeschaltet | アンロック済み | Desbloqueado |
| People holds your people, open invites and blocked. Notifications holds haptics and Super Psst effects. | Kişiler'de kişilerin, açık davetler ve engellenenler var. Bildirimler'de titreşimler ve Super Psst efektleri var. | En Personas está tu gente, las invitaciones abiertas y los bloqueados. En Notificaciones, la vibración y los efectos de Super Psst. | Unter „Leute“: deine Leute, offene Einladungen und Blockierte. Unter „Mitteilungen“: Haptik und Super-Psst-Effekte. | 「メンバー」にはメンバー、未使用の招待、ブロック中の人。「通知」には触覚と Super Psst のエフェクトがあります。 | Em Pessoas ficam sua galera, convites abertos e bloqueados. Em Notificações, vibração e efeitos do Super Psst. |
| Privacy and help | Gizlilik ve yardım | Privacidad y ayuda | Datenschutz und Hilfe | プライバシーとヘルプ | Privacidade e ajuda |
| Rate Psst on the App Store | Psst'i App Store'da puanla | Califica Psst en el App Store | Psst im App Store bewerten | App StoreでPsstを評価 | Avalie o Psst na App Store |
| Opens the App Store | App Store'u açar | Abre el App Store | Öffnet den App Store | App Storeを開きます | Abre a App Store |
| Delete account | Hesabı sil | Eliminar cuenta | Account löschen | アカウントを削除 | Apagar conta |
| Delete your account? | Hesabın silinsin mi? | ¿Eliminar tu cuenta? | Deinen Account löschen? | アカウントを削除しますか？ | Apagar sua conta? |
| This removes your name, connections, and Psst history from Psst's server. It can't be undone. | Bu işlem adını, bağlantılarını ve Psst geçmişini Psst sunucusundan siler. Geri alınamaz. | Esto borra tu nombre, tus conexiones y tu historial de Psst del servidor de Psst. No se puede deshacer. | Damit werden dein Name, deine Verbindungen und dein Psst-Verlauf vom Psst-Server gelöscht. Das lässt sich nicht rückgängig machen. | 名前、つながり、Psstの履歴がPsstのサーバーから削除されます。元に戻せません。 | Isso apaga seu nome, suas conexões e seu histórico do Psst do servidor do Psst. Não dá para desfazer. |
| Sundays at 6 PM: your Pssts, your #1 and your longest streak. Only you see it. | Pazar günleri 18:00'de: Psst'lerin, 1 numaran ve en uzun serin. Sadece sen görürsün. | Los domingos a las 6 p. m.: tus Pssts, tu #1 y tu racha más larga. Solo tú lo ves. | Sonntags um 18 Uhr: deine Pssts, deine Nr. 1 und deine längste Serie. Nur du siehst es. | 毎週日曜18時：あなたのPsst、1位の人、最長の連続記録。あなたにしか見えません。 | Aos domingos às 18h: seus Pssts, seu nº 1 e sua maior sequência. Só você vê. |
| Couldn't save that. Try again. | Kaydedilemedi. Tekrar dene. | No se pudo guardar. Inténtalo de nuevo. | Konnte nicht gespeichert werden. Versuch es nochmal. | 保存できませんでした。もう一度試してください。 | Não deu para salvar. Tente de novo. |
| One reminder at 8 PM if a streak is about to go out, never more than one a day. A free streak freeze once a month saves a missed day; Psst+ gets unlimited freezes. | Bir seri bitmek üzereyse saat 20:00'de tek hatırlatma, günde birden fazla asla. Ayda bir ücretsiz seri dondurma kaçırılan bir günü kurtarır; Psst+ ile dondurma sınırsız. | Un recordatorio a las 8 p. m. si una racha está por apagarse, nunca más de uno al día. Un congelador de racha gratis al mes salva un día perdido; con Psst+ son ilimitados. | Eine Erinnerung um 20 Uhr, wenn eine Serie gleich abreißt, nie mehr als eine am Tag. Ein kostenloser Serien-Freeze pro Monat rettet einen verpassten Tag; mit Psst+ unbegrenzt. | 連続記録が途切れそうなとき、20時に1回だけお知らせ（1日1回まで）。月1回の無料フリーズで1日抜けても記録が続きます。Psst+ならフリーズ無制限。 | Um lembrete às 20h se uma sequência estiver para acabar, nunca mais de um por dia. Um congelamento grátis por mês salva um dia perdido; com Psst+ eles são ilimitados. |
| Yours are unlimited. | Seninkiler sınırsız. | Los tuyos son ilimitados. | Deine sind unbegrenzt. | あなたは無制限です。 | Os seus são ilimitados. |
| This month's freeze is ready. | Bu ayın dondurması hazır. | El congelador de este mes está listo. | Der Freeze für diesen Monat ist bereit. | 今月のフリーズは使えます。 | O congelamento deste mês está disponível. |
| This month's freeze is used. | Bu ayın dondurması kullanıldı. | Ya usaste el congelador de este mes. | Der Freeze für diesen Monat ist verbraucht. | 今月のフリーズは使用済みです。 | O congelamento deste mês já foi usado. |
| No one yet. | Henüz kimse yok. | Aún no hay nadie. | Noch niemand. | まだ誰もいません。 | Ninguém ainda. |
| Sort everyone by most recent | Herkesi en yeniye göre sırala | Ordenar a todos por lo más reciente | Alle nach zuletzt sortieren | 全員を新しい順に並べる | Ordenar todos pelos mais recentes |
| Tap someone for Super Psst, colour, remove, block or report. Hold and drag a band on home to move it. | Super Psst, renk, kaldırma, engelleme ya da bildirme için birine dokun. Taşımak için ana ekranda bir şeridi basılı tutup sürükle. | Toca a alguien para Super Psst, color, quitar, bloquear o reportar. Mantén y arrastra una franja en el inicio para moverla. | Tippe auf jemanden für Super Psst, Farbe, Entfernen, Blockieren oder Melden. Halte und zieh einen Streifen auf der Startseite, um ihn zu verschieben. | 人をタップするとSuper Psst、カラー、削除、ブロック、報告ができます。ホームで帯を長押ししてドラッグすると移動できます。 | Toque em alguém para Super Psst, cor, remover, bloquear ou denunciar. Segure e arraste uma faixa no início para mover. |
| Couldn't load invites. Try again. | Davetler yüklenemedi. Tekrar dene. | No se pudieron cargar las invitaciones. Inténtalo de nuevo. | Einladungen konnten nicht geladen werden. Versuch es nochmal. | 招待を読み込めませんでした。もう一度試してください。 | Não deu para carregar os convites. Tente de novo. |
| Loading invites… | Davetler yükleniyor… | Cargando invitaciones… | Einladungen werden geladen … | 招待を読み込み中… | Carregando convites… |
| Psst waiting | Psst bekliyor | Psst esperando | Psst wartet | Psstが待機中 | Psst esperando |
| Expires %@ | Bitiş: %@ | Vence %@ | Läuft ab %@ | 期限：%@ | Expira %@ |
| Cancel invite %@ | %@ davetini iptal et | Cancelar invitación %@ | Einladung %@ zurückziehen | 招待%@をキャンセル | Cancelar convite %@ |
| Open invites | Açık davetler | Invitaciones abiertas | Offene Einladungen | 未使用の招待 | Convites abertos |
| Each works for up to 10 people. Cancel one to stop new joins. | Her biri en fazla 10 kişi için geçerli. Yeni katılımları durdurmak için birini iptal et. | Cada una sirve para hasta 10 personas. Cancela una para que nadie más se una. | Jede gilt für bis zu 10 Personen. Zieh eine zurück, damit niemand mehr beitritt. | それぞれ最大10人まで。キャンセルすると新しい参加を止められます。 | Cada um vale para até 10 pessoas. Cancele um para ninguém mais entrar. |
| Couldn't cancel %@. It may still work. Try again. | %@ iptal edilemedi. Hâlâ çalışıyor olabilir. Tekrar dene. | No se pudo cancelar %@. Puede que aún funcione. Inténtalo de nuevo. | %@ konnte nicht zurückgezogen werden. Er könnte noch gelten. Versuch es nochmal. | %@をキャンセルできませんでした。まだ使えるかもしれません。もう一度試してください。 | Não deu para cancelar %@. Ele ainda pode funcionar. Tente de novo. |
| Couldn't load blocked people. Try again. | Engellenenler yüklenemedi. Tekrar dene. | No se pudo cargar a las personas bloqueadas. Inténtalo de nuevo. | Blockierte konnten nicht geladen werden. Versuch es nochmal. | ブロック中の人を読み込めませんでした。もう一度試してください。 | Não deu para carregar os bloqueados. Tente de novo. |
| Loading blocked people… | Engellenenler yükleniyor… | Cargando personas bloqueadas… | Blockierte werden geladen … | ブロック中の人を読み込み中… | Carregando bloqueados… |
| No one. | Kimse yok. | Nadie. | Niemand. | いません。 | Ninguém. |
| Unblock | Engeli kaldır | Desbloquear | Freigeben | ブロック解除 | Desbloquear |
| Blocked | Engellenenler | Bloqueados | Blockiert | ブロック中 | Bloqueados |
| Couldn't unblock %@. Try again. | %@ kişisinin engeli kaldırılamadı. Tekrar dene. | No se pudo desbloquear a %@. Inténtalo de nuevo. | %@ konnte nicht freigegeben werden. Versuch es nochmal. | %@のブロックを解除できませんでした。もう一度試してください。 | Não deu para desbloquear %@. Tente de novo. |
| Turn on sounds | Sesleri aç | Activar sonidos | Töne einschalten | サウンドをオンにする | Ativar sons |
| Turn on notifications | Bildirimleri aç | Activar notificaciones | Mitteilungen einschalten | 通知をオンにする | Ativar notificações |
| Open notification settings | Bildirim ayarlarını aç | Abrir ajustes de notificaciones | Mitteilungseinstellungen öffnen | 通知設定を開く | Abrir ajustes de notificação |
| Haptic feedback | Titreşim | Vibración | Haptisches Feedback | 触覚フィードバック | Vibração |
| Super Psst sounds and effects | Super Psst sesleri ve efektleri | Sonidos y efectos de Super Psst | Super-Psst-Töne und -Effekte | Super Psstのサウンドとエフェクト | Sons e efeitos do Super Psst |
| Turn off Super effects to receive them like ordinary Pssts. Silent mode and Focus still apply. | Normal Psst gibi almak için Super efektlerini kapat. Sessiz mod ve Odak yine geçerli. | Desactiva los efectos Super para recibirlos como Pssts normales. El modo silencio y Concentración siguen aplicando. | Schalte Super-Effekte aus, um sie wie normale Pssts zu bekommen. Stummmodus und Fokus gelten weiterhin. | Superエフェクトをオフにすると、通常のPsstとして届きます。消音モードと集中モードは引き続き有効です。 | Desative os efeitos Super para receber como Pssts comuns. O modo silencioso e o Foco continuam valendo. |
| Privacy policy | Gizlilik politikası | Política de privacidad | Datenschutzerklärung | プライバシーポリシー | Política de privacidade |
| Terms of use | Kullanım koşulları | Términos de uso | Nutzungsbedingungen | 利用規約 | Termos de uso |
| Help and support | Yardım ve destek | Ayuda y soporte | Hilfe und Support | ヘルプとサポート | Ajuda e suporte |
| Psst stores your name, connections, the last 30 days of Pssts and doodles, a running count of Pssts with each person, your settings and your notification token. Psst+ also keeps a purchase record for verification. It doesn't read your contacts or location. ⚑ | Psst; adını, bağlantılarını, son 30 günün Psst'lerini ve karalamalarını, her kişiyle toplam Psst sayını, ayarlarını ve bildirim belirtecini saklar. Psst+ doğrulama için bir satın alma kaydı da tutar. Kişilerini ya da konumunu okumaz. | Psst guarda tu nombre, tus conexiones, los Pssts y dibujitos de los últimos 30 días, un conteo de Pssts con cada persona, tus ajustes y tu token de notificaciones. Psst+ también guarda un registro de compra para verificarla. No lee tus contactos ni tu ubicación. | Psst speichert deinen Namen, deine Verbindungen, die Pssts und Kritzeleien der letzten 30 Tage, eine laufende Zahl der Pssts mit jeder Person, deine Einstellungen und dein Mitteilungs-Token. Psst+ speichert außerdem einen Kaufbeleg zur Prüfung. Psst liest weder deine Kontakte noch deinen Standort. | Psstが保存するのは、名前、つながり、過去30日間のPsstとらくがき、相手ごとのPsst累計数、設定、通知トークンです。Psst+は確認のため購入記録も保存します。連絡先や位置情報は読み取りません。 | O Psst guarda seu nome, suas conexões, os Pssts e rabiscos dos últimos 30 dias, uma contagem de Pssts com cada pessoa, seus ajustes e seu token de notificação. O Psst+ também guarda um registro de compra para verificação. Ele não lê seus contatos nem sua localização. |
| Quiet: Pssts go to Notification Center without a sound. | Sessiz: Psst'ler sessizce Bildirim Merkezi'ne gider. | Silencioso: los Pssts van al Centro de notificaciones sin sonido. | Leise: Pssts landen ohne Ton in der Mitteilungszentrale. | サイレント：Psstは音なしで通知センターに届きます。 | Silencioso: os Pssts vão para a Central de Notificações sem som. |
| On. Sounds and alert style follow your iPhone's settings, including Focus and silent mode. | Açık. Sesler ve uyarı stili, Odak ve sessiz mod dahil iPhone ayarlarına uyar. | Activadas. Los sonidos y el estilo de alerta siguen los ajustes de tu iPhone, incluidos Concentración y el modo silencio. | Ein. Töne und Hinweisstil folgen den Einstellungen deines iPhone, auch Fokus und Stummmodus. | オン。サウンドと通知スタイルは、集中モードや消音モードを含むiPhoneの設定に従います。 | Ativadas. Sons e estilo de alerta seguem os ajustes do seu iPhone, incluindo Foco e modo silencioso. |
| Off. Pssts still wait for you in the app. | Kapalı. Psst'ler yine de uygulamada seni bekler. | Desactivadas. Los Pssts te siguen esperando en la app. | Aus. Pssts warten trotzdem in der App auf dich. | オフ。Psstはアプリで受け取れます。 | Desativadas. Os Pssts continuam te esperando no app. |
| Off. You chose Not now when you started; turn them on to hear when someone pssts you. | Kapalı. Başlarken Şimdi değil'i seçtin; biri psst atınca duymak için aç. | Desactivadas. Elegiste Ahora no al empezar; actívalas para enterarte cuando alguien te mande un psst. | Aus. Du hast am Anfang „Nicht jetzt“ gewählt; schalte sie ein, um zu hören, wenn dir jemand ein Psst schickt. | オフ。最初に「今はしない」を選びました。Psstが届いたときに知るにはオンにしてください。 | Desativadas. Você escolheu Agora não no início; ative para ouvir quando alguém te mandar um psst. |
| Couldn't delete your account. It's still here. Try again. | Hesabın silinemedi. Hâlâ duruyor. Tekrar dene. | No se pudo eliminar tu cuenta. Sigue aquí. Inténtalo de nuevo. | Dein Account konnte nicht gelöscht werden. Er ist noch da. Versuch es nochmal. | アカウントを削除できませんでした。アカウントはそのままです。もう一度試してください。 | Não deu para apagar sua conta. Ela continua aqui. Tente de novo. |
| YOU | SEN | TÚ | DU | あなた | VOCÊ |
| Your name: %@ | Adın: %@ | Tu nombre: %@ | Dein Name: %@ | あなたの名前：%@ | Seu nome: %@ |
| Add the name your people see. | Seninkilerin göreceği adı ekle. | Agrega el nombre que ve tu gente. | Füge den Namen hinzu, den deine Leute sehen. | みんなに表示される名前を追加しよう。 | Adicione o nome que sua galera vê. |
| Add your name | Adını ekle | Agrega tu nombre | Namen hinzufügen | 名前を追加 | Adicione seu nome |
| Edit name | Adı düzenle | Editar nombre | Namen ändern | 名前を編集 | Editar nome |
| Remove %@ | %@ kişisini kaldır | Quitar a %@ | %@ entfernen | %@を削除 | Remover %@ |
| Remove %@? | %@ kaldırılsın mı? | ¿Quitar a %@? | %@ entfernen? | %@を削除しますか？ | Remover %@? |
| Block %@? | %@ engellensin mi? | ¿Bloquear a %@? | %@ blockieren? | %@をブロックしますか？ | Bloquear %@? |
| Report %@? | %@ bildirilsin mi? | ¿Reportar a %@? | %@ melden? | %@を報告しますか？ | Denunciar %@? |
| You both stop seeing each other in Psst. You can connect again later with a new invite. | Psst'te birbirinizi artık görmezsiniz. Daha sonra yeni bir davetle tekrar bağlanabilirsiniz. | Dejarán de verse en Psst. Pueden volver a conectarse después con una invitación nueva. | Ihr seht euch in Psst nicht mehr. Mit einer neuen Einladung könnt ihr euch später wieder verbinden. | Psst上でお互いが見えなくなります。あとで新しい招待で再びつながれます。 | Vocês deixam de se ver no Psst. Dá para se conectar de novo depois com um novo convite. |
| %@ can't send you a Psst or connect with you again, and isn't told. You can unblock in Settings. | %@ sana Psst gönderemez, seninle tekrar bağlanamaz ve bundan haberi olmaz. Engeli Ayarlar'dan kaldırabilirsin. | %@ no podrá mandarte un Psst ni volver a conectarse contigo, y no se le avisa. Puedes desbloquear en Ajustes. | %@ kann dir kein Psst mehr schicken oder sich wieder mit dir verbinden und erfährt nichts davon. Freigeben kannst du in den Einstellungen. | %@はあなたにPsstを送ったり再びつながったりできなくなります。相手には通知されません。設定でブロックを解除できます。 | %@ não poderá te mandar um Psst nem se conectar de novo, e não fica sabendo. Dá para desbloquear em Ajustes. |
| %@ is blocked and we'll review your report within 24 hours. %@ isn't told. | %1$@ engellendi; bildirimini 24 saat içinde inceleyeceğiz. %2$@ bundan haberdar edilmez. | %1$@ queda bloqueado y revisaremos tu reporte en 24 horas. A %2$@ no se le avisa. | %1$@ ist blockiert und wir prüfen deine Meldung innerhalb von 24 Stunden. %2$@ erfährt nichts davon. | %1$@をブロックしました。報告は24時間以内に確認します。%2$@には通知されません。 | %1$@ foi bloqueado e vamos analisar sua denúncia em até 24 horas. %2$@ não fica sabendo. |
| Remove | Kaldır | Quitar | Entfernen | 削除 | Remover |
| Block | Engelle | Bloquear | Blockieren | ブロック | Bloquear |
| Report and block | Bildir ve engelle | Reportar y bloquear | Melden und blockieren | 報告してブロック | Denunciar e bloquear |
| Couldn't do that | Bu yapılamadı | No se pudo hacer | Das hat nicht geklappt | できませんでした | Não deu para fazer isso |
| Nothing changed with %@. Try again. | %@ ile hiçbir şey değişmedi. Tekrar dene. | No cambió nada con %@. Inténtalo de nuevo. | Mit %@ hat sich nichts geändert. Versuch es nochmal. | %@との関係は変わっていません。もう一度試してください。 | Nada mudou com %@. Tente de novo. |
| %@ isn't here any more. | %@ artık burada değil. | %@ ya no está aquí. | %@ ist nicht mehr da. | %@はもういません。 | %@ não está mais aqui. |
| That person isn't here any more. | Bu kişi artık burada değil. | Esa persona ya no está aquí. | Diese Person ist nicht mehr da. | その人はもういません。 | Essa pessoa não está mais aqui. |
| Today's Super Psst is used. Tap the cat on a band to see when it resets. | Bugünkü Super Psst kullanıldı. Ne zaman yenileneceğini görmek için bir şeritteki kediye dokun. | Ya usaste el Super Psst de hoy. Toca el gato de una franja para ver cuándo se renueva. | Das heutige Super Psst ist verbraucht. Tippe auf die Katze in einem Streifen, um zu sehen, wann es zurückkommt. | 今日のSuper Psstは使用済みです。帯のネコをタップすると、いつ戻るか確認できます。 | O Super Psst de hoje já foi usado. Toque no gato de uma faixa para ver quando ele volta. |

- ⚑ **Psst stores your name, connections, the last 30 days of Pssts and doodles, a running count of Pssts with each person, your settings and your notification token. Psst+ also keeps a purchase record for verification. It doesn't read your contacts or location.**: Privacy copy: worth a check that it still matches the privacy policy wording in each language once the site is translated.

## Psst+

| English | tr | es-MX (es-419) | de | ja | pt-BR |
|---|---|---|---|---|---|
| Unlocked. Thank you! | Açıldı. Teşekkürler! | Desbloqueado. ¡Gracias! | Freigeschaltet. Danke! | アンロック済み。ありがとう！ | Desbloqueado. Valeu! |
| One purchase. Yours for good. | Tek satın alma. Sonsuza dek senin. | Un solo pago. Tuyo para siempre. | Einmal kaufen. Für immer deins. | 1回の購入でずっと使えます。 | Uma compra. Seu para sempre. |
| App icon | Uygulama simgesi | Ícono de la app | App-Icon | アプリアイコン | Ícone do app |
| Band colours: hold someone's band → Colour… | Şerit renkleri: birinin şeridine basılı tut → Renk… | Colores de franja: mantén la franja de alguien → Color… | Streifenfarben: Halte den Streifen einer Person → Farbe … | 帯のカラー：相手の帯を長押し → カラー… | Cores das faixas: segure a faixa de alguém → Cor… |
| Looks | Görünüm | Apariencia | Look | 見た目 | Visual |
| Your whisper sound | Fısıltı sesin | Tu sonido de susurro | Dein Flüsterton | あなたのささやきサウンド | Seu som de sussurro |
| Three-person and Lock Screen widgets | Üç kişilik ve Kilitli Ekran widget'ları | Widgets de tres personas y de pantalla bloqueada | Widgets für drei Personen und den Sperrbildschirm | 3人用とロック画面のウィジェット | Widgets de três pessoas e da Tela Bloqueada |
| Four more doodle stamps | Dört karalama damgası daha | Cuatro sellos más para dibujitos | Vier weitere Kritzel-Stempel | らくがきスタンプがあと4つ | Mais quatro carimbos de rabisco |
| Also: band colours and app icons | Ayrıca: şerit renkleri ve uygulama simgeleri | Además: colores de franja e íconos de la app | Außerdem: Streifenfarben und App-Icons | ほかに：帯のカラーとアプリアイコン | E mais: cores das faixas e ícones do app |
| Unlock for %@ | %@ karşılığında aç | Desbloquear por %@ | Für %@ freischalten | %@でアンロック | Desbloquear por %@ |
| Couldn't reach the App Store. Try again. | App Store'a ulaşılamadı. Tekrar dene. | No se pudo conectar con el App Store. Inténtalo de nuevo. | Der App Store ist nicht erreichbar. Versuch es nochmal. | App Storeにつながりませんでした。もう一度試してください。 | Não deu para falar com a App Store. Tente de novo. |
| Restoring… | Geri yükleniyor… | Restaurando… | Wird wiederhergestellt … | 復元中… | Restaurando… |
| Psst+ restored. | Psst+ geri yüklendi. | Psst+ restaurado. | Psst+ wiederhergestellt. | Psst+を復元しました。 | Psst+ restaurado. |
| No Psst+ purchase found for this Apple Account. | Bu Apple Hesabı için Psst+ satın alımı bulunamadı. | No se encontró una compra de Psst+ para esta cuenta de Apple. | Für diesen Apple Account wurde kein Psst+-Kauf gefunden. | このApple AccountにはPsst+の購入が見つかりません。 | Nenhuma compra do Psst+ encontrada para esta Conta Apple. |
| Waiting for approval. Psst+ unlocks by itself once it's approved. | Onay bekleniyor. Onaylanınca Psst+ kendiliğinden açılır. | Esperando aprobación. Psst+ se desbloquea solo al aprobarse. | Wartet auf Freigabe. Psst+ schaltet sich danach von selbst frei. | 承認待ちです。承認されると自動でPsst+が使えます。 | Aguardando aprovação. O Psst+ libera sozinho quando for aprovado. |
| Pssting, replies and invites are always free. Super Pssts keep pacing limits, and recipients control their sounds and effects. | Psst atmak, yanıtlar ve davetler her zaman ücretsiz. Super Psst'lerin hız sınırı vardır; alıcılar kendi seslerini ve efektlerini yönetir. | Mandar psst, responder e invitar siempre es gratis. Los Super Pssts tienen límites de ritmo, y quien los recibe controla sus sonidos y efectos. | Pssten, Antworten und Einladungen sind immer kostenlos. Super Pssts haben Tempolimits, und Empfänger bestimmen ihre Töne und Effekte selbst. | Psst、返信、招待はいつでも無料。Super Psstには送信ペースの制限があり、受け取る側がサウンドとエフェクトを選べます。 | Mandar psst, responder e convidar é sempre grátis. Super Pssts têm limite de ritmo, e quem recebe controla seus sons e efeitos. |
| Couldn't change the icon. Try again. | Simge değiştirilemedi. Tekrar dene. | No se pudo cambiar el ícono. Inténtalo de nuevo. | Das Icon konnte nicht geändert werden. Versuch es nochmal. | アイコンを変更できませんでした。もう一度試してください。 | Não deu para mudar o ícone. Tente de novo. |
| Play %@ | %@ sesini çal | Reproducir %@ | %@ abspielen | %@を再生 | Tocar %@ |
| Whisper sound | Fısıltı sesi | Sonido de susurro | Flüsterton | ささやきサウンド | Som de sussurro |
| Couldn't save your sound. Try again. | Sesin kaydedilemedi. Tekrar dene. | No se pudo guardar tu sonido. Inténtalo de nuevo. | Dein Ton konnte nicht gespeichert werden. Versuch es nochmal. | サウンドを保存できませんでした。もう一度試してください。 | Não deu para salvar seu som. Tente de novo. |
| How Pssts sound on this iPhone. Silent mode and Focus still apply. | Psst'lerin bu iPhone'da nasıl duyulacağı. Sessiz mod ve Odak yine geçerli. | Cómo suenan los Pssts en este iPhone. El modo silencio y Concentración siguen aplicando. | So klingen Pssts auf diesem iPhone. Stummmodus und Fokus gelten weiterhin. | このiPhoneでのPsstの音。消音モードと集中モードは引き続き有効です。 | Como os Pssts soam neste iPhone. O modo silencioso e o Foco continuam valendo. |
| YOUR WORD | KELİMEN | TU PALABRA | DEIN WORT | あなたの言葉 | SUA PALAVRA |
| SAY IT YOUR WAY | KENDİ TARZINDA SÖYLE | DILO A TU MANERA | SAG ES AUF DEINE ART | あなたらしく伝えよう | DIGA DO SEU JEITO |
| Your people see this when you psst them. | Psst attığında seninkiler bunu görür. | Tu gente ve esto cuando le mandas un psst. | Das sehen deine Leute, wenn du ihnen ein Psst schickst. | Psstすると、相手にはこう表示されます。 | Sua galera vê isso quando você manda um psst. |
| Pick the word your people see when you psst them. | Psst attığında seninkilerin göreceği kelimeyi seç. | Elige la palabra que ve tu gente cuando le mandas un psst. | Wähl das Wort, das deine Leute sehen, wenn du ihnen ein Psst schickst. | Psstしたときに相手に表示される言葉を選ぼう。 | Escolha a palavra que sua galera vê quando você manda um psst. |
| Couldn't save your word. Try again. | Kelimen kaydedilemedi. Tekrar dene. | No se pudo guardar tu palabra. Inténtalo de nuevo. | Dein Wort konnte nicht gespeichert werden. Versuch es nochmal. | 言葉を保存できませんでした。もう一度試してください。 | Não deu para salvar sua palavra. Tente de novo. |
| What your people see: %@, %@ | Seninkilerin gördüğü: %1$@, %2$@ | Lo que ve tu gente: %1$@, %2$@ | Das sehen deine Leute: %1$@, %2$@ | 相手に表示される内容：%1$@、%2$@ | O que sua galera vê: %1$@, %2$@ |
| Colour | Renk | Color | Farbe | カラー | Cor |
| Use the usual colour | Her zamanki rengi kullan | Usar el color de siempre | Die übliche Farbe nehmen | いつものカラーにする | Usar a cor de sempre |
| Only your phone shows this. | Bunu sadece senin telefonun gösterir. | Solo se ve en tu teléfono. | Das sieht man nur auf deinem Handy. | このスマホにだけ表示されます。 | Só aparece no seu celular. |
| %@'s colour | %@ rengi | Color de %@ | Farbe für %@ | %@のカラー | Cor de %@ |
| The purchase didn't go through. You haven't been charged. | Satın alma tamamlanmadı. Ücret alınmadı. | La compra no se completó. No se te cobró nada. | Der Kauf hat nicht geklappt. Dir wurde nichts berechnet. | 購入が完了しませんでした。料金は請求されていません。 | A compra não foi concluída. Você não foi cobrado. |
| Indigo | Çivit | Índigo | Indigo | インディゴ | Índigo |
| Rose | Gül | Rosa | Rosé | ローズ | Rosé |
| Blue | Mavi | Azul | Blau | ブルー | Azul |
| Emerald | Zümrüt | Esmeralda | Smaragd | エメラルド | Esmeralda |
| Rust | Pas | Óxido | Rost | ラスト | Ferrugem |
| Ochre | Okr | Ocre | Ocker | オーカー | Ocre |
| Charcoal | Kömür | Carbón | Anthrazit | チャコール | Carvão |
| Raspberry | Ahududu | Frambuesa | Himbeere | ラズベリー | Framboesa |
| Navy | Lacivert | Azul marino | Marine | ネイビー | Azul-marinho |
| Forest | Orman | Bosque | Wald | フォレスト | Floresta |
| Teal | Camgöbeği | Verde azulado | Petrol | ティール | Azul-petróleo |
| Crimson | Kızıl | Carmesí | Karmesin | クリムゾン | Carmesim |
| Purple | Mor | Morado | Lila | パープル | Roxo |
| Night | Gece | Noche | Nacht | ナイト | Noite |
| Mischief | Yaramaz | Travieso | Frechdachs | いたずら | Travesso |
| Gold | Altın | Dorado | Gold | ゴールド | Dourado |
| Pink | Pembe | Rosa | Pink | ピンク | Rosa |
| Whisper | Fısıltı | Susurro | Flüstern | ささやき | Sussurro |
| Soft | Yumuşak | Suave | Sanft | ソフト | Suave |
| Quick | Hızlı | Rápido | Kurz | クイック | Rápido |
| Double | Çift | Doble | Doppelt | ダブル | Duplo |
| Low | Pes | Grave | Tief | ロー | Grave |
| Long | Uzun | Largo | Lang | ロング | Longo |

## Doodle pad and stamps

| English | tr | es-MX (es-419) | de | ja | pt-BR |
|---|---|---|---|---|---|
| To %@ | %@ için | Para %@ | Für %@ | %@へ | Para %@ |
| SEND DOODLE | KARALAMAYI GÖNDER | ENVIAR DIBUJITO | KRITZELEI SENDEN | らくがきを送る | ENVIAR RABISCO |
| That's all the ink. Send it, or undo a line. | Mürekkep bitti. Gönder ya da bir çizgiyi geri al. | Se acabó la tinta. Envíalo o deshaz una línea. | Die Tinte ist alle. Schick es ab oder nimm eine Linie zurück. | インク切れです。送るか、線を1本取り消してください。 | A tinta acabou. Envie ou desfaça uma linha. |
| Undo | Geri al | Deshacer | Widerrufen | 取り消す | Desfazer |
| Draw here | Buraya çiz | Dibuja aquí | Hier malen | ここに描く | Desenhe aqui |
| Drawing area | Çizim alanı | Área de dibujo | Malfläche | 描画エリア | Área de desenho |
| Discard this doodle? | Bu karalama silinsin mi? | ¿Descartar este dibujito? | Diese Kritzelei verwerfen? | このらくがきを破棄しますか？ | Descartar este rabisco? |
| Keep drawing | Çizmeye devam et | Seguir dibujando | Weitermalen | 描き続ける | Continuar desenhando |
| Discard | Sil | Descartar | Verwerfen | 破棄 | Descartar |
| Your drawing will be lost. | Çizimin kaybolacak. | Tu dibujo se perderá. | Deine Zeichnung geht verloren. | 描いた絵は消えます。 | Seu desenho será perdido. |
| %@ placed. | %@ yerleştirildi. | %@ colocado. | %@ platziert. | %@を配置しました。 | %@ colocado. |
| Draw with one finger. | Tek parmakla çiz. | Dibuja con un dedo. | Mal mit einem Finger. | 指1本で描きます。 | Desenhe com um dedo. |
| Tap to place the %@ stamp. ⚑ | %@ damgasını yerleştirmek için dokun. | Toca para colocar el sello %@. | Tippe, um den Stempel %@ zu platzieren. | タップして%@スタンプを配置。 | Toque para colocar o carimbo %@. |
| Heart | Kalp | Corazón | Herz | ハート | Coração |
| Star | Yıldız | Estrella | Stern | スター | Estrela |
| Snowflake | Kar tanesi | Copo de nieve | Schneeflocke | 雪の結晶 | Floco de neve |
| Smile | Gülücük | Sonrisa | Smiley | スマイル | Sorriso |
| Flower | Çiçek | Flor | Blume | 花 | Flor |
| Sparkle | Pırıltı | Destello | Funkeln | キラキラ | Brilho |
| Comes with Psst+. | Psst+ ile gelir. | Viene con Psst+. | Gibt es mit Psst+. | Psst+で使えます。 | Vem com o Psst+. |
| Tap the drawing to place it. Activate again to go back to drawing. | Yerleştirmek için çizime dokun. Çizime dönmek için tekrar etkinleştir. | Toca el dibujo para colocarlo. Actívalo de nuevo para volver a dibujar. | Tippe auf die Zeichnung, um ihn zu platzieren. Nochmal aktivieren, um weiterzumalen. | 絵をタップして配置。もう一度選ぶと描画に戻ります。 | Toque no desenho para colocar. Ative de novo para voltar a desenhar. |
| Then tap the drawing to place it. | Sonra yerleştirmek için çizime dokun. | Luego toca el dibujo para colocarlo. | Dann tippe auf die Zeichnung, um ihn zu platzieren. | そのあと絵をタップして配置します。 | Depois toque no desenho para colocar. |
| %@ stamp | %@ damgası | Sello %@ | Stempel %@ | %@スタンプ | Carimbo %@ |
| Place in the centre | Ortaya yerleştir | Colocar en el centro | In die Mitte setzen | 中央に配置 | Colocar no centro |
| from %@ ⚑ | %@'den | de %@ | von %@ | %@より | de %@ |
| A doodle from %@ | %@ kişisinden bir karalama | Un dibujito de %@ | Eine Kritzelei von %@ | %@からのらくがき | Um rabisco de %@ |

- ⚑ **Tap to place the %@ stamp.**: VoiceOver hint; %@ is the stamp name in lowercase.
- ⚑ **from %@**: Turkish: the suffix after a name depends on its last vowel; '%@'den' is wrong for some names (Mia'dan). Consider 'gönderen: %@' if exactness matters.

## Local demo (no backend configured)

| English | tr | es-MX (es-419) | de | ja | pt-BR |
|---|---|---|---|---|---|
| Your phone | Senin telefonun | Tu teléfono | Dein Handy | あなたのスマホ | Seu celular |
| LOCAL DEMO · ALEX’S SIDE | YEREL DEMO · ALEX'İN TARAFI | DEMO LOCAL · LADO DE ALEX | LOKALE DEMO · ALEX’ SEITE | ローカルデモ・ALEX側 | DEMO LOCAL · LADO DO ALEX |
| Nothing from you yet. | Henüz senden bir şey yok. | Aún nada de tu parte. | Noch nichts von dir. | まだあなたから何も届いていません。 | Nada seu ainda. |
| Plays a Psst back in the local demo. | Yerel demoda geri Psst çalar. | Reproduce un Psst de vuelta en la demo local. | Spielt in der lokalen Demo ein Psst zurück. | ローカルデモでPsstを返します。 | Toca um Psst de volta na demo local. |
| Local demo. Nothing leaves this phone. | Yerel demo. Hiçbir şey bu telefondan çıkmaz. | Demo local. Nada sale de este teléfono. | Lokale Demo. Nichts verlässt dieses Handy. | ローカルデモ。このスマホの外には何も送られません。 | Demo local. Nada sai deste celular. |
| Tap to %@ back | Geri %@ için dokun | Toca para responder con %@ | Tippe, um mit %@ zu antworten | タップして%@を返す | Toque para responder com %@ |
| %@ back · demo only | Geri %@ · sadece demo | %@ de vuelta · solo demo | %@ zurück · nur Demo | %@を返信・デモのみ | %@ de volta · só demo |
| %@ back · seen in demo | Geri %@ · demoda görüldü | %@ de vuelta · visto en la demo | %@ zurück · in der Demo gesehen | %@を返信・デモで既読 | %@ de volta · visto na demo |
| Paused briefly. Try again shortly. | Kısa bir mola. Birazdan tekrar dene. | En pausa un momento. Inténtalo en un rato. | Kurz pausiert. Versuch es gleich nochmal. | 少しだけ一時停止中。少ししてからもう一度。 | Pausa rápida. Tente de novo daqui a pouco. |
| Paused for a moment after several taps | Birkaç dokunuştan sonra kısa bir mola | En pausa un momento tras varios toques | Nach mehreren Tippern kurz pausiert | 連続タップのため少し一時停止中 | Pausa rápida depois de vários toques |
| LOCAL DEMO | YEREL DEMO | DEMO LOCAL | LOKALE DEMO | ローカルデモ | DEMO LOCAL |
| Plays a Psst locally. Nothing is sent. | Psst'i yerel olarak çalar. Hiçbir şey gönderilmez. | Reproduce un Psst en el teléfono. No se envía nada. | Spielt ein Psst lokal ab. Es wird nichts gesendet. | Psstをこの端末で再生します。何も送信されません。 | Toca um Psst localmente. Nada é enviado. |
| Alex’s side | Alex'in tarafı | Lado de Alex | Alex’ Seite | Alex側 | Lado do Alex |
| View Alex's phone (simulated) | Alex'in telefonunu gör (simülasyon) | Ver el teléfono de Alex (simulado) | Alex’ Handy ansehen (simuliert) | Alexのスマホを見る（シミュレーション） | Ver o celular do Alex (simulado) |
| Fictional Alex. Nothing leaves this phone. | Hayali Alex. Hiçbir şey bu telefondan çıkmaz. | Alex es ficticio. Nada sale de este teléfono. | Alex ist erfunden. Nichts verlässt dieses Handy. | Alexは架空の人物です。このスマホの外には何も送られません。 | Alex é fictício. Nada sai deste celular. |
| %@ · demo only | %@ · sadece demo | %@ · solo demo | %@ · nur Demo | %@・デモのみ | %@ · só demo |
| %@ · seen in demo | %@ · demoda görüldü | %@ · visto en la demo | %@ · in der Demo gesehen | %@・デモで既読 | %@ · visto na demo |
| %@ back from Alex | Alex'ten geri %@ | %@ de vuelta de Alex | %@ zurück von Alex | Alexから%@が返ってきました | %@ de volta do Alex |
| A little breather. Try again shortly. | Kısa bir mola. Birazdan tekrar dene. | Un respiro. Inténtalo en un rato. | Kurze Verschnaufpause. Versuch es gleich nochmal. | ちょっとひと休み。少ししてからもう一度。 | Uma pausinha. Tente de novo daqui a pouco. |
| Alex sent %@ back | Alex geri %@ gönderdi | Alex te respondió con %@ | Alex hat %@ zurückgeschickt | Alexが%@を返しました | Alex mandou %@ de volta |
| Invites work in the real app. Alex is pretend: nothing here leaves this phone. | Davetler gerçek uygulamada çalışır. Alex hayali: buradan hiçbir şey bu telefondan çıkmaz. | Las invitaciones funcionan en la app real. Alex es de mentiritas: nada de aquí sale de este teléfono. | Einladungen gehen in der echten App. Alex ist nur gespielt: Nichts hier verlässt dieses Handy. | 招待は本番のアプリで使えます。Alexは架空なので、ここから何も送られません。 | Convites funcionam no app de verdade. O Alex é de mentirinha: nada daqui sai deste celular. |

## Notifications from the app itself

| English | tr | es-MX (es-419) | de | ja | pt-BR |
|---|---|---|---|---|---|
| Psst back ⚑ | Sen de psst | Psst de vuelta | Psst zurück | Psstを返す | Psst de volta |
| Couldn't send your %@ to %@. Open Psst to try again. | %1$@ %2$@ kişisine gönderilemedi. Tekrar denemek için Psst'i aç. | No se pudo enviar tu %1$@ a %2$@. Abre Psst para reintentar. | Dein %1$@ an %2$@ ging nicht raus. Öffne Psst, um es nochmal zu versuchen. | %2$@に%1$@を送れませんでした。Psstを開いてもう一度試してください。 | Não deu para enviar seu %1$@ para %2$@. Abra o Psst para tentar de novo. |

- ⚑ **Psst back**: The notification button and the widget pill's intent name.

## Widgets, Control Center and Shortcuts

| English | tr | es-MX (es-419) | de | ja | pt-BR |
|---|---|---|---|---|---|
| Your person | Senin kişin | Tu persona | Deine Person | あなたの1人 | Sua pessoa |
| One tap sends a Psst to the person at the top of Psst. | Tek dokunuş, Psst'te en üstteki kişiye Psst gönderir. | Un toque envía un Psst a la persona hasta arriba en Psst. | Ein Tipp schickt ein Psst an die Person ganz oben in Psst. | ワンタップで、Psstのいちばん上の人にPsstを送ります。 | Um toque envia um Psst para a pessoa no topo do Psst. |
| Psst+ puts your person here | Psst+ kişini buraya koyar | Psst+ pone a tu persona aquí | Mit Psst+ ist deine Person hier | Psst+でここにあなたの1人を | O Psst+ coloca sua pessoa aqui |
| Tap to psst | Psst atmak için dokun | Toca para mandar un psst | Tippen für ein Psst | タップしてPsst | Toque para mandar psst |
| Invite someone to psst | Psst'lemek için birini davet et | Invita a alguien para mandarle psst | Lade jemanden zum Pssten ein | Psstする相手を招待しよう | Convide alguém para mandar psst |
| Your people | Seninkiler | Tu gente | Deine Leute | あなたのメンバー | Sua galera |
| Tap someone to send them a Psst. | Psst göndermek için birine dokun. | Toca a alguien para enviarle un Psst. | Tippe auf jemanden, um ein Psst zu senden. | タップしてPsstを送ろう。 | Toque em alguém para enviar um Psst. |
| Psst+ puts your people here | Psst+ seninkileri buraya koyar | Psst+ pone a tu gente aquí | Mit Psst+ sind deine Leute hier | Psst+でここにメンバーを | O Psst+ coloca sua galera aqui |
| pssted you just now ⚑ | Az önce psst attı | Psst justo ahora | Psst gerade eben | たった今Psst | Psst agora mesmo |
| pssted you %lldm ago | %lld dk önce psst attı | Psst hace %lld min | Psst vor %lld Min. | %lld分前にPsst | Psst há %lld min |
| pssted you %lldh ago | %lld sa önce psst attı | Psst hace %lld h | Psst vor %lld Std. | %lld時間前にPsst | Psst há %lld h |
| pssted you %lldd ago | %lld gün önce psst attı | Psst hace %lld d | Psst vor %lld T. | %lld日前にPsst | Psst há %lld d |
| A doodle from %@. Opens Psst. | %@ kişisinden bir karalama. Psst'i açar. | Un dibujito de %@. Abre Psst. | Eine Kritzelei von %@. Öffnet Psst. | %@からのらくがき。Psstを開きます。 | Um rabisco de %@. Abre o Psst. |
| SENT ✓ | GİTTİ ✓ | ENVIADO ✓ | GESENDET ✓ | 送信済み ✓ | ENVIADO ✓ |
| PAUSED | MOLADA | EN PAUSA | PAUSE | 一時停止中 | PAUSADO |
| Paused, try in a minute | Molada, bir dakika sonra dene | En pausa, intenta en un minuto | Pause, versuch es gleich nochmal | 一時停止中。1分後にどうぞ | Pausado, tente em um minuto |
| Psst %@ back | %@ kişisine geri psst | Psst de vuelta a %@ | Psst zurück an %@ | %@にPsstを返す | Psst de volta para %@ |
| Sends a Psst from the widget without opening the app. | Uygulamayı açmadan widget'tan Psst gönderir. | Envía un Psst desde el widget sin abrir la app. | Sendet ein Psst vom Widget, ohne die App zu öffnen. | アプリを開かずにウィジェットからPsstを送ります。 | Envia um Psst pelo widget sem abrir o app. |
| Person | Kişi | Persona | Person | 相手 | Pessoa |
| Send a Psst | Psst gönder | Enviar un Psst | Ein Psst senden | Psstを送る | Enviar um Psst |
| Sends a Psst without opening the app. | Uygulamayı açmadan Psst gönderir. | Envía un Psst sin abrir la app. | Sendet ein Psst, ohne die App zu öffnen. | アプリを開かずにPsstを送ります。 | Envia um Psst sem abrir o app. |
| Psst sent to %@ | %@ kişisine Psst gönderildi | Psst enviado a %@ | Psst an %@ gesendet | %@にPsstを送りました | Psst enviado para %@ |
| Sent ✓ | Gitti ✓ | Enviado ✓ | Gesendet ✓ | 送信済み ✓ | Enviado ✓ |
| Open Psst and invite someone first. | Önce Psst'i aç ve birini davet et. | Primero abre Psst e invita a alguien. | Öffne zuerst Psst und lade jemanden ein. | まずPsstを開いて誰かを招待してください。 | Primeiro abra o Psst e convide alguém. |
| Open Psst once, then try again. | Psst'i bir kez aç, sonra tekrar dene. | Abre Psst una vez y vuelve a intentarlo. | Öffne Psst einmal und versuch es dann nochmal. | 一度Psstを開いてから、もう一度試してください。 | Abra o Psst uma vez e tente de novo. |
| Your Psst didn't send. Try again. | Psst'in gönderilemedi. Tekrar dene. | Tu Psst no se envió. Inténtalo de nuevo. | Dein Psst ging nicht raus. Versuch es nochmal. | Psstを送れませんでした。もう一度試してください。 | Seu Psst não foi enviado. Tente de novo. |
| Paused, try in a minute. | Molada, bir dakika sonra dene. | En pausa, intenta en un minuto. | Pause, versuch es gleich nochmal. | 一時停止中。1分後にどうぞ。 | Pausado, tente em um minuto. |
| Psst someone | Birine psst | Psst a alguien | Jemandem pssten | 誰かにPsst | Psst para alguém |

- ⚑ **pssted you just now**: Small widget line under the name; shortened to Psst + time in the other languages.

## Brand and layout strings (not translated)

`psst`, `Psst`, `Psst!`, `Psst+`, `PSST+`, `PSST`, `Super Psst`, `super psst`, `Mia`, `ABCDEFGH`, `·`, `%lld`

## App Store screenshot captions (store round 2A, 20 Dec 2026)

Drawn by scripts/screenshots/render.js from scripts/screenshots/captions.json. `|` is a line break, `[ ]` the underlined words. Native check done (owner, 21 Dec 2026), along with the translated store listings in docs/ASO.md (descriptions, keywords, promotional text).

### tr

| # | English | Translation |
|---|---|---|
| 1 | Psst back from|[your widget.] / One tap. No opening the app. | Widget'tan|[sen de psst.] / Tek dokunuş. Uygulamayı açmadan. |
| 2 | Miss them?|[Psst] them. / One tap says thinking of you. | Özledin mi?|[Psst] gönder. / Tek dokunuş: aklımdasın. |
| 3 | Draw them|a [doodle.] / It lands on their Home Screen. | Ona bir|[çizim] yap. / Ana ekranına düşer. |
| 4 | You were both|[thinking it.] / Psst within 10 seconds of each other. | Aynı anda|[düşündünüz.] / 10 saniye içinde birbirinize psst gönderin. |
| 5 | Your doodle is|the [invite.] / Sealed until they join. | Çizimin|[davetiye.] / Katılana kadar mühürlü. |
| 6 | Keep your|streak [warm.] / Psst each other every day. | Serini|[sıcak] tut. / Her gün birbirinize psst gönderin. |
| 7 | Say it|[your way.] / Pick the word your people see. | Kendi|[kelimen.] / İnsanlarının göreceği kelimeyi seç. |
| 8 | Just your|[people.] / No ads. No feed. No contacts upload. Invite only. | Sadece senin|[insanların.] / Reklam yok. Akış yok. Rehber yüklenmez. Sadece davetle. |
| chips | No ads, No feed, No strangers, No contacts upload, Invite only, Delete anytime | Reklam yok, Akış yok, Yabancı yok, Rehber yüklenmez, Sadece davetle, İstediğin an sil |
| widget | PSST BACK · from Mia | SEN DE PSST · Mia'dan |

### es-MX

| # | English | Translation |
|---|---|---|
| 1 | Psst back from|[your widget.] / One tap. No opening the app. | Psst de vuelta|[desde el widget.] / Un toque. Sin abrir la app. |
| 2 | Miss them?|[Psst] them. / One tap says thinking of you. | ¿Lo extrañas?|[Mándale] un Psst. / Un toque dice “pienso en ti”. |
| 3 | Draw them|a [doodle.] / It lands on their Home Screen. | Hazle un|[dibujo.] / Llega a su pantalla de inicio. |
| 4 | You were both|[thinking it.] / Psst within 10 seconds of each other. | Los dos|[lo pensaron.] / Psst con 10 segundos de diferencia. |
| 5 | Your doodle is|the [invite.] / Sealed until they join. | Tu dibujo es|la [invitación.] / Sellado hasta que se une. |
| 6 | Keep your|streak [warm.] / Psst each other every day. | Mantengan|viva la [racha.] / Mándense un Psst cada día. |
| 7 | Say it|[your way.] / Pick the word your people see. | Dilo|[a tu manera.] / Elige la palabra que ve tu gente. |
| 8 | Just your|[people.] / No ads. No feed. No contacts upload. Invite only. | Solo|[tu gente.] / Sin anuncios. Sin feed. Sin subir contactos. Solo por invitación. |
| chips | No ads, No feed, No strangers, No contacts upload, Invite only, Delete anytime | Sin anuncios, Sin feed, Sin desconocidos, Sin subir contactos, Solo por invitación, Bórrala cuando quieras |
| widget | PSST BACK · from Mia | PSST DE VUELTA · de Mia |

### de-DE

| # | English | Translation |
|---|---|---|
| 1 | Psst back from|[your widget.] / One tap. No opening the app. | Psst zurück|[vom Widget.] / Ein Tippen. Ohne die App zu öffnen. |
| 2 | Miss them?|[Psst] them. / One tap says thinking of you. | Vermisst du sie?|Schick ein [Psst.] / Ein Tippen sagt: Ich denk an dich. |
| 3 | Draw them|a [doodle.] / It lands on their Home Screen. | Schick eine|[Zeichnung.] / Sie landet auf dem Home-Bildschirm. |
| 4 | You were both|[thinking it.] / Psst within 10 seconds of each other. | Ihr dachtet|[beide dran.] / Psst innerhalb von 10 Sekunden. |
| 5 | Your doodle is|the [invite.] / Sealed until they join. | Die Zeichnung|[lädt ein.] / Versiegelt, bis sie beitreten. |
| 6 | Keep your|streak [warm.] / Psst each other every day. | Halte die|Serie [warm.] / Schickt euch jeden Tag ein Psst. |
| 7 | Say it|[your way.] / Pick the word your people see. | Sag es|[auf deine Art.] / Wähle das Wort, das deine Leute sehen. |
| 8 | Just your|[people.] / No ads. No feed. No contacts upload. Invite only. | Nur deine|[Leute.] / Keine Werbung. Kein Feed. Kein Kontakte-Upload. Nur auf Einladung. |
| chips | No ads, No feed, No strangers, No contacts upload, Invite only, Delete anytime | Keine Werbung, Kein Feed, Keine Fremden, Kein Kontakte-Upload, Nur auf Einladung, Jederzeit löschbar |
| widget | PSST BACK · from Mia | PSST ZURÜCK · von Mia |

### ja

| # | English | Translation |
|---|---|---|
| 1 | Psst back from|[your widget.] / One tap. No opening the app. | ウィジェットから|[Psstを返す。] / ワンタップ。|アプリを開かずに。 |
| 2 | Miss them?|[Psst] them. / One tap says thinking of you. | 会いたい？|[Psst]しよう。 / ワンタップで|「想ってるよ」。 |
| 3 | Draw them|a [doodle.] / It lands on their Home Screen. | 落書きを|[送ろう。] / 相手のホーム画面に|届きます。 |
| 4 | You were both|[thinking it.] / Psst within 10 seconds of each other. | ふたりとも|[同じ瞬間。] / 10秒以内にPsstし合うと|光ります。 |
| 5 | Your doodle is|the [invite.] / Sealed until they join. | 落書きが|[招待状。] / 参加するまで|封をしたまま。 |
| 6 | Keep your|streak [warm.] / Psst each other every day. | 連続記録を|[つなごう。] / 毎日Psstし合おう。 |
| 7 | Say it|[your way.] / Pick the word your people see. | あなたの|[言葉で。] / 相手に表示される|言葉を選べます。 |
| 8 | Just your|[people.] / No ads. No feed. No contacts upload. Invite only. | 大切な人|[だけ。] / 広告なし。フィードなし。|連絡先アップロードなし。|招待制。 |
| chips | No ads, No feed, No strangers, No contacts upload, Invite only, Delete anytime | 広告なし, フィードなし, 知らない人なし, 連絡先アップロードなし, 招待制, いつでも削除 |
| widget | PSST BACK · from Mia | PSSTを返す · Miaから |

### pt-BR

| # | English | Translation |
|---|---|---|
| 1 | Psst back from|[your widget.] / One tap. No opening the app. | Psst de volta|[pelo widget.] / Um toque. Sem abrir o app. |
| 2 | Miss them?|[Psst] them. / One tap says thinking of you. | Saudade?|[Manda] um Psst. / Um toque diz “pensando em você”. |
| 3 | Draw them|a [doodle.] / It lands on their Home Screen. | Faça um|[desenho.] / Ele aparece na tela de início. |
| 4 | You were both|[thinking it.] / Psst within 10 seconds of each other. | Vocês dois|[pensaram junto.] / Psst com até 10 segundos de diferença. |
| 5 | Your doodle is|the [invite.] / Sealed until they join. | Seu desenho|é o [convite.] / Lacrado até a pessoa entrar. |
| 6 | Keep your|streak [warm.] / Psst each other every day. | Mantenha a|[sequência.] / Mandem um Psst todo dia. |
| 7 | Say it|[your way.] / Pick the word your people see. | Do seu|[jeito.] / Escolha a palavra que a sua gente vê. |
| 8 | Just your|[people.] / No ads. No feed. No contacts upload. Invite only. | Só a sua|[gente.] / Sem anúncios. Sem feed. Sem enviar contatos. Só por convite. |
| chips | No ads, No feed, No strangers, No contacts upload, Invite only, Delete anytime | Sem anúncios, Sem feed, Sem estranhos, Sem enviar contatos, Só por convite, Apague quando quiser |
| widget | PSST BACK · from Mia | PSST DE VOLTA · da Mia |

## Server notifications (1.0.12, owner picks 1B 2A 3A 4A 5A, 21 Dec 2026)

Pushes the server writes, as keys in Psst/Localizable.xcstrings (extractionState manual: no code uses them, iOS looks them up when a push arrives). 1B: Turkish says "aramıza katıldı", not "geldi". Read on the "Psst Notifications" page.

| English key | tr | es-419 | de | ja | pt-BR |
|---|---|---|---|---|---|
| %@ is in | %@ aramıza katıldı | %@ ya está | %@ ist dabei | %@が参加しました | %@ entrou |
| %@ got your doodle and joined. Tap to psst them. | %@ çizimini aldı ve aramıza katıldı. Psst atmak için dokun. | %@ recibió tu dibujo y se unió. Toca para mandarle un psst. | %@ hat deine Zeichnung bekommen und ist dabei. Tippe, um ein Psst zu schicken. | %@があなたの落書きを受け取って参加しました。タップしてPsstしよう。 | %@ recebeu seu desenho e entrou. Toque para mandar um psst. |
| %@ got your Psst and joined. Tap to psst them. | %@ Psst'ini aldı ve aramıza katıldı. Psst atmak için dokun. | %@ recibió tu Psst y se unió. Toca para mandarle un psst. | %@ hat dein Psst bekommen und ist dabei. Tippe, um ein Psst zu schicken. | %@があなたのPsstを受け取って参加しました。タップしてPsstしよう。 | %@ recebeu seu Psst e entrou. Toque para mandar um psst. |
| Tap to send your first Psst | İlk Psst'ini göndermek için dokun | Toca para mandar tu primer Psst | Tippe, um dein erstes Psst zu schicken | タップして最初のPsstを送ろう | Toque para mandar seu primeiro Psst |
| Your Psst is still waiting | Psst'in hâlâ bekliyor | Tu Psst sigue esperando | Dein Psst wartet noch | あなたのPsstがまだ待っています | Seu Psst ainda está esperando |
| Send it again? | Tekrar göndermek ister misin? | ¿Lo mandas otra vez? | Nochmal schicken? | もう一度送る？ | Mandar de novo? |
| Your week: 1 Psst | Haftan: 1 Psst | Tu semana: 1 Psst | Deine Woche: 1 Psst | 今週：Psst 1回 | Sua semana: 1 Psst |
| Your week: %@ Pssts | Haftan: %@ Psst | Tu semana: %@ Pssts | Deine Woche: %@ Pssts | 今週：Psst %@回 | Sua semana: %@ Pssts |
| %@ is still your #1. | %@ hâlâ 1 numaran. | %@ sigue siendo tu #1. | %@ ist immer noch deine Nr. 1. | %@が今週も1位。 | %@ continua sendo seu nº 1. |
| %@ is your new #1. | %@ yeni 1 numaran. | %@ es tu nuevo #1. | %@ ist deine neue Nr. 1. | %@が新しい1位。 | %@ é seu novo nº 1. |
| %@ is your #1. | %@ 1 numaran. | %@ es tu #1. | %@ ist deine Nr. 1. | %@が1位。 | %@ é seu nº 1. |
| %1$@ is still your #1. You and %2$@ are on a %3$@-day streak. | %1$@ hâlâ 1 numaran. %2$@ ile %3$@ günlük serideysiniz. | %1$@ sigue siendo tu #1. Tú y %2$@ llevan una racha de %3$@ días. | %1$@ ist immer noch deine Nr. 1. Du und %2$@ habt eine Serie von %3$@ Tagen. | %1$@が今週も1位。%2$@とは%3$@日連続。 | %1$@ continua sendo seu nº 1. Você e %2$@ estão numa sequência de %3$@ dias. |
| %1$@ is your new #1. You and %2$@ are on a %3$@-day streak. | %1$@ yeni 1 numaran. %2$@ ile %3$@ günlük serideysiniz. | %1$@ es tu nuevo #1. Tú y %2$@ llevan una racha de %3$@ días. | %1$@ ist deine neue Nr. 1. Du und %2$@ habt eine Serie von %3$@ Tagen. | %1$@が新しい1位。%2$@とは%3$@日連続。 | %1$@ é seu novo nº 1. Você e %2$@ estão numa sequência de %3$@ dias. |
| %1$@ is your #1. You and %2$@ are on a %3$@-day streak. | %1$@ 1 numaran. %2$@ ile %3$@ günlük serideysiniz. | %1$@ es tu #1. Tú y %2$@ llevan una racha de %3$@ días. | %1$@ ist deine Nr. 1. Du und %2$@ habt eine Serie von %3$@ Tagen. | %1$@が1位。%2$@とは%3$@日連続。 | %1$@ é seu nº 1. Você e %2$@ estão numa sequência de %3$@ dias. |
| Your %1$@-day streak with %2$@ ends at midnight 🔥 | %2$@ ile %1$@ günlük serin gece yarısı bitiyor 🔥 | Tu racha de %1$@ días con %2$@ termina a medianoche 🔥 | Deine Serie von %1$@ Tagen mit %2$@ endet um Mitternacht 🔥 | %2$@との%1$@日連続が今夜0時で途切れます 🔥 | Sua sequência de %1$@ dias com %2$@ termina à meia-noite 🔥 |
| Your %1$@-day streak with %2$@ needs a Psst today 🔥 | %2$@ ile %1$@ günlük serin bugün bir Psst bekliyor 🔥 | Tu racha de %1$@ días con %2$@ necesita un Psst hoy 🔥 | Deine Serie von %1$@ Tagen mit %2$@ braucht heute ein Psst 🔥 | %2$@との%1$@日連続、今日Psstしよう 🔥 | Sua sequência de %1$@ dias com %2$@ precisa de um Psst hoje 🔥 |
| Quiet week. Psst %@? | Sakin bir hafta. %@ için bir Psst? | Semana tranquila. ¿Un Psst para %@? | Ruhige Woche. Psst an %@? | 静かな一週間。%@にPsstする？ | Semana calma. Um Psst pra %@? |

## 1.0.13 daily prompts (owner picks 1A 2A on the "Psst 1.0.13 Words" page, 23 Dec 2026)

Psst/Live/DailyPrompt.swift; the short caption shows on the other person's polaroid. Every row is ⚑: no native speaker has read these yet.

| # | English · caption | tr | es-419 | de | ja | pt-BR |
|---|---|---|---|---|---|---|
| 1 ⚑ | Draw your breakfast · your breakfast | Kahvaltını çiz · kahvaltın | Dibuja tu desayuno · tu desayuno | Mal dein Frühstück · dein Frühstück | 朝ごはんを描いて · 朝ごはん | Desenhe seu café da manhã · seu café da manhã |
| 2 ⚑ | Draw how today feels · how today feels | Bugün nasıl hissettirdiğini çiz · bugünün hissi | Dibuja cómo se siente hoy · cómo se siente hoy | Mal, wie sich heute anfühlt · wie sich heute anfühlt | 今日の気分を描いて · 今日の気分 | Desenhe como está o dia de hoje · como está o dia de hoje |
| 3 ⚑ | Draw what's on your desk · what's on your desk | Masanda ne var, çiz · masandakiler | Dibuja lo que hay en tu escritorio · lo que hay en tu escritorio | Mal, was auf deinem Tisch liegt · was auf deinem Tisch liegt | 机の上にあるものを描いて · 机の上のもの | Desenhe o que tem na sua mesa · o que tem na sua mesa |
| 4 ⚑ | Draw the view from your window · the view from your window | Pencerenden görünen manzarayı çiz · pencerendeki manzara | Dibuja la vista desde tu ventana · la vista desde tu ventana | Mal den Blick aus deinem Fenster · der Blick aus deinem Fenster | 窓から見える景色を描いて · 窓からの景色 | Desenhe a vista da sua janela · a vista da sua janela |
| 5 ⚑ | Draw the weather right now · the weather right now | Şu anki havayı çiz · şu anki hava | Dibuja el clima de ahora · el clima de ahora | Mal das Wetter gerade · das Wetter gerade | 今の天気を描いて · 今の天気 | Desenhe o tempo agora · o tempo agora |
| 6 ⚑ | Draw your favourite snack · your favourite snack | En sevdiğin atıştırmalığı çiz · en sevdiğin atıştırmalık | Dibuja tu snack favorito · tu snack favorito | Mal deinen Lieblingssnack · dein Lieblingssnack | 好きなおやつを描いて · 好きなおやつ | Desenhe seu lanchinho favorito · seu lanchinho favorito |
| 7 ⚑ | Draw something that made you smile · something that made you smile | Seni gülümseten bir şeyi çiz · seni gülümseten bir şey | Dibuja algo que te hizo sonreír · algo que te hizo sonreír | Mal etwas, das dich zum Lächeln gebracht hat · etwas, das dich zum Lächeln gebracht hat | 笑顔になったものを描いて · 笑顔になったもの | Desenhe algo que te fez sorrir · algo que te fez sorrir |
| 8 ⚑ | Draw your lunch · your lunch | Öğle yemeğini çiz · öğle yemeğin | Dibuja tu almuerzo · tu almuerzo | Mal dein Mittagessen · dein Mittagessen | お昼ごはんを描いて · お昼ごはん | Desenhe seu almoço · seu almoço |
| 9 ⚑ | Draw your dinner · your dinner | Akşam yemeğini çiz · akşam yemeğin | Dibuja tu cena · tu cena | Mal dein Abendessen · dein Abendessen | 晩ごはんを描いて · 晩ごはん | Desenhe seu jantar · seu jantar |
| 10 ⚑ | Draw your drink right now · your drink right now | Şu an ne içiyorsan çiz · şu anki içeceğin | Dibuja lo que estás tomando ahora · lo que estás tomando | Mal dein Getränk gerade · dein Getränk gerade | 今飲んでいるものを描いて · 今飲んでいるもの | Desenhe o que você está bebendo agora · o que você está bebendo |
| 11 ⚑ | Draw the song in your head · the song in your head | Kafanda çalan şarkıyı çiz · kafandaki şarkı | Dibuja la canción que traes en la cabeza · la canción en tu cabeza | Mal den Song in deinem Kopf · der Song in deinem Kopf | 頭の中で流れている曲を描いて · 頭の中の曲 | Desenhe a música que não sai da sua cabeça · a música na sua cabeça |
| 12 ⚑ | Draw your mood as a cloud · your mood as a cloud | Ruh hâlini bir bulut olarak çiz · bulut gibi ruh hâlin | Dibuja tu ánimo como una nube · tu ánimo como nube | Mal deine Laune als Wolke · deine Laune als Wolke | 今の気分を雲で描いて · 雲で描いた気分 | Desenhe seu humor como uma nuvem · seu humor como nuvem |
| 13 ⚑ | Draw something green · something green | Yeşil bir şey çiz · yeşil bir şey | Dibuja algo verde · algo verde | Mal etwas Grünes · etwas Grünes | 緑色のものを描いて · 緑色のもの | Desenhe algo verde · algo verde |
| 14 ⚑ | Draw something round · something round | Yuvarlak bir şey çiz · yuvarlak bir şey | Dibuja algo redondo · algo redondo | Mal etwas Rundes · etwas Rundes | 丸いものを描いて · 丸いもの | Desenhe algo redondo · algo redondo |
| 15 ⚑ | Draw your favourite animal · your favourite animal | En sevdiğin hayvanı çiz · en sevdiğin hayvan | Dibuja tu animal favorito · tu animal favorito | Mal dein Lieblingstier · dein Lieblingstier | 好きな動物を描いて · 好きな動物 | Desenhe seu animal favorito · seu animal favorito |
| 16 ⚑ | Draw a plant near you · a plant near you | Yakınındaki bir bitkiyi çiz · yakınındaki bir bitki | Dibuja una planta cerca de ti · una planta cerca de ti | Mal eine Pflanze in deiner Nähe · eine Pflanze in deiner Nähe | 近くにある植物を描いて · 近くの植物 | Desenhe uma planta perto de você · uma planta perto de você |
| 17 ⚑ | Draw something you can hear · something you can hear | Duyabildiğin bir şeyi çiz · duyduğun bir şey | Dibuja algo que puedas oír · algo que oyes | Mal etwas, das du gerade hörst · etwas, das du hörst | 今聞こえるものを描いて · 聞こえるもの | Desenhe algo que você está ouvindo · algo que você está ouvindo |
| 18 ⚑ | Draw your dream holiday · your dream holiday | Hayalindeki tatili çiz · hayalindeki tatil | Dibuja tus vacaciones soñadas · tus vacaciones soñadas | Mal deinen Traumurlaub · dein Traumurlaub | 夢の休暇を描いて · 夢の休暇 | Desenhe suas férias dos sonhos · suas férias dos sonhos |
| 19 ⚑ | Draw a place you miss · a place you miss | Özlediğin bir yeri çiz · özlediğin bir yer | Dibuja un lugar que extrañas · un lugar que extrañas | Mal einen Ort, den du vermisst · ein Ort, den du vermisst | 恋しい場所を描いて · 恋しい場所 | Desenhe um lugar de que você sente saudade · um lugar de que você sente saudade |
| 20 ⚑ | Draw your weekend plan · your weekend plan | Hafta sonu planını çiz · hafta sonu planın | Dibuja tu plan para el fin de semana · tu plan de fin de semana | Mal deinen Plan fürs Wochenende · dein Plan fürs Wochenende | 週末の予定を描いて · 週末の予定 | Desenhe seu plano pro fim de semana · seu plano pro fim de semana |
| 21 ⚑ | Draw something you're grateful for · something you're grateful for | Minnettar olduğun bir şeyi çiz · minnettar olduğun bir şey | Dibuja algo que agradeces · algo que agradeces | Mal etwas, wofür du dankbar bist · etwas, wofür du dankbar bist | 感謝していることを描いて · 感謝していること | Desenhe algo que você agradece · algo que você agradece |
| 22 ⚑ | Draw the last thing you bought · the last thing you bought | En son aldığın şeyi çiz · en son aldığın şey | Dibuja lo último que compraste · lo último que compraste | Mal das Letzte, was du gekauft hast · das Letzte, was du gekauft hast | 最後に買ったものを描いて · 最後に買ったもの | Desenhe a última coisa que você comprou · a última coisa que você comprou |
| 23 ⚑ | Draw your favourite fruit · your favourite fruit | En sevdiğin meyveyi çiz · en sevdiğin meyve | Dibuja tu fruta favorita · tu fruta favorita | Mal dein Lieblingsobst · dein Lieblingsobst | 好きな果物を描いて · 好きな果物 | Desenhe sua fruta favorita · sua fruta favorita |
| 24 ⚑ | Draw a tiny monster · a tiny monster | Minicik bir canavar çiz · minicik bir canavar | Dibuja un monstruito · un monstruito | Mal ein kleines Monster · ein kleines Monster | ちっちゃなモンスターを描いて · ちっちゃなモンスター | Desenhe um monstrinho · um monstrinho |
| 25 ⚑ | Draw a robot · a robot | Bir robot çiz · bir robot | Dibuja un robot · un robot | Mal einen Roboter · ein Roboter | ロボットを描いて · ロボット | Desenhe um robô · um robô |
| 26 ⚑ | Draw a silly cat · a silly cat | Komik bir kedi çiz · komik bir kedi | Dibuja un gato chistoso · un gato chistoso | Mal eine alberne Katze · eine alberne Katze | おどけたネコを描いて · おどけたネコ | Desenhe um gato bobinho · um gato bobinho |
| 27 ⚑ | Draw a happy dog · a happy dog | Mutlu bir köpek çiz · mutlu bir köpek | Dibuja un perro feliz · un perro feliz | Mal einen fröhlichen Hund · ein fröhlicher Hund | うれしそうなイヌを描いて · うれしそうなイヌ | Desenhe um cachorro feliz · um cachorro feliz |
| 28 ⚑ | Draw the sky right now · the sky right now | Şu anki gökyüzünü çiz · şu anki gökyüzü | Dibuja el cielo de ahora · el cielo de ahora | Mal den Himmel gerade · der Himmel gerade | 今の空を描いて · 今の空 | Desenhe o céu agora · o céu agora |
| 29 ⚑ | Draw the moon · the moon | Ay'ı çiz · Ay | Dibuja la luna · la luna | Mal den Mond · der Mond | 月を描いて · 月 | Desenhe a lua · a lua |
| 30 ⚑ | Draw your favourite dessert · your favourite dessert | En sevdiğin tatlıyı çiz · en sevdiğin tatlı | Dibuja tu postre favorito · tu postre favorito | Mal deinen Lieblingsnachtisch · dein Lieblingsnachtisch | 好きなデザートを描いて · 好きなデザート | Desenhe sua sobremesa favorita · sua sobremesa favorita |
| 31 ⚑ | Draw a house for a snail · a house for a snail | Bir salyangoz için ev çiz · salyangoz için bir ev | Dibuja una casa para un caracol · una casa para un caracol | Mal ein Haus für eine Schnecke · ein Haus für eine Schnecke | カタツムリのおうちを描いて · カタツムリのおうち | Desenhe uma casa para um caracol · uma casa para um caracol |
| 32 ⚑ | Draw a hat for a frog · a hat for a frog | Bir kurbağa için şapka çiz · kurbağa için bir şapka | Dibuja un sombrero para una rana · un sombrero para una rana | Mal einen Hut für einen Frosch · ein Hut für einen Frosch | カエルの帽子を描いて · カエルの帽子 | Desenhe um chapéu para um sapo · um chapéu para um sapo |
| 33 ⚑ | Draw your superpower · your superpower | Süper gücünü çiz · süper gücün | Dibuja tu superpoder · tu superpoder | Mal deine Superkraft · deine Superkraft | あなたの超能力を描いて · 超能力 | Desenhe seu superpoder · seu superpoder |
| 34 ⚑ | Draw what you'd cook for me · what you'd cook for me | Bana ne pişirirdin, çiz · bana pişireceğin şey | Dibuja lo que me cocinarías · lo que me cocinarías | Mal, was du für mich kochen würdest · was du für mich kochen würdest | わたしに作ってくれる料理を描いて · 作ってくれる料理 | Desenhe o que você cozinharia pra mim · o que você cozinharia pra mim |
| 35 ⚑ | Draw a gift for me · a gift for me | Bana bir hediye çiz · bana bir hediye | Dibújame un regalo · un regalo para mí | Mal ein Geschenk für mich · ein Geschenk für mich | わたしへのプレゼントを描いて · わたしへのプレゼント | Desenhe um presente pra mim · um presente pra mim |
| 36 ⚑ | Draw us as two shapes · us as two shapes | İkimizi iki şekil olarak çiz · iki şekil olarak biz | Dibújanos como dos figuras · nosotros como dos figuras | Mal uns als zwei Formen · wir als zwei Formen | わたしたちを2つの形で描いて · 2つの形のわたしたち | Desenhe a gente como duas formas · a gente como duas formas |
| 37 ⚑ | Draw an underwater friend · an underwater friend | Su altından bir arkadaş çiz · su altından bir arkadaş | Dibuja un amigo del mar · un amigo del mar | Mal einen Freund unter Wasser · ein Freund unter Wasser | 海の中の友だちを描いて · 海の中の友だち | Desenhe um amigo do fundo do mar · um amigo do fundo do mar |
| 38 ⚑ | Draw your happy place · your happy place | Mutlu olduğun yeri çiz · mutlu olduğun yer | Dibuja tu lugar feliz · tu lugar feliz | Mal deinen Wohlfühlort · dein Wohlfühlort | ほっとできる場所を描いて · ほっとできる場所 | Desenhe seu lugar feliz · seu lugar feliz |
| 39 ⚑ | Draw something cosy · something cosy | Sıcacık bir şey çiz · sıcacık bir şey | Dibuja algo acogedor · algo acogedor | Mal etwas Gemütliches · etwas Gemütliches | ぬくぬくするものを描いて · ぬくぬくするもの | Desenhe algo aconchegante · algo aconchegante |
| 40 ⚑ | Draw a flower · a flower | Bir çiçek çiz · bir çiçek | Dibuja una flor · una flor | Mal eine Blume · eine Blume | 花を描いて · 花 | Desenhe uma flor · uma flor |
| 41 ⚑ | Draw a tree · a tree | Bir ağaç çiz · bir ağaç | Dibuja un árbol · un árbol | Mal einen Baum · ein Baum | 木を描いて · 木 | Desenhe uma árvore · uma árvore |
| 42 ⚑ | Draw something in your bag · something in your bag | Çantandaki bir şeyi çiz · çantandaki bir şey | Dibuja algo que traes en la bolsa · algo de tu bolsa | Mal etwas aus deiner Tasche · etwas aus deiner Tasche | かばんの中のものを描いて · かばんの中のもの | Desenhe algo da sua bolsa · algo da sua bolsa |
| 43 ⚑ | Draw your favourite mug · your favourite mug | En sevdiğin kupayı çiz · en sevdiğin kupa | Dibuja tu taza favorita · tu taza favorita | Mal deine Lieblingstasse · deine Lieblingstasse | お気に入りのマグを描いて · お気に入りのマグ | Desenhe sua caneca favorita · sua caneca favorita |
| 44 ⚑ | Draw the best sandwich · the best sandwich | En iyi sandviçi çiz · en iyi sandviç | Dibuja el mejor sándwich · el mejor sándwich | Mal das beste Sandwich · das beste Sandwich | 最高のサンドイッチを描いて · 最高のサンドイッチ | Desenhe o melhor sanduíche · o melhor sanduíche |
| 45 ⚑ | Draw your perfect pizza · your perfect pizza | Hayalindeki pizzayı çiz · hayalindeki pizza | Dibuja tu pizza perfecta · tu pizza perfecta | Mal deine perfekte Pizza · deine perfekte Pizza | 理想のピザを描いて · 理想のピザ | Desenhe sua pizza perfeita · sua pizza perfeita |
| 46 ⚑ | Draw your morning in one line · your morning in one line | Sabahını tek çizgiyle çiz · tek çizgiyle sabahın | Dibuja tu mañana en una sola línea · tu mañana en una línea | Mal deinen Morgen in einer Linie · dein Morgen in einer Linie | 今朝を一筆で描いて · 一筆の今朝 | Desenhe sua manhã numa linha só · sua manhã numa linha |
| 47 ⚑ | Draw your evening · your evening | Akşamını çiz · akşamın | Dibuja tu noche · tu noche | Mal deinen Abend · dein Abend | 今夜の過ごし方を描いて · 今夜の過ごし方 | Desenhe sua noite · sua noite |
| 48 ⚑ | Draw a dream you had · a dream you had | Gördüğün bir rüyayı çiz · gördüğün bir rüya | Dibuja un sueño que tuviste · un sueño que tuviste | Mal einen Traum, den du hattest · ein Traum, den du hattest | 見た夢を描いて · 見た夢 | Desenhe um sonho que você teve · um sonho que você teve |
| 49 ⚑ | Draw a rainy day · a rainy day | Yağmurlu bir gün çiz · yağmurlu bir gün | Dibuja un día de lluvia · un día de lluvia | Mal einen Regentag · ein Regentag | 雨の日を描いて · 雨の日 | Desenhe um dia de chuva · um dia de chuva |
| 50 ⚑ | Draw a sunny day · a sunny day | Güneşli bir gün çiz · güneşli bir gün | Dibuja un día soleado · un día soleado | Mal einen Sonnentag · ein Sonnentag | 晴れの日を描いて · 晴れの日 | Desenhe um dia de sol · um dia de sol |
| 51 ⚑ | Draw a snowman · a snowman | Bir kardan adam çiz · bir kardan adam | Dibuja un muñeco de nieve · un muñeco de nieve | Mal einen Schneemann · ein Schneemann | 雪だるまを描いて · 雪だるま | Desenhe um boneco de neve · um boneco de neve |
| 52 ⚑ | Draw a party · a party | Bir parti çiz · bir parti | Dibuja una fiesta · una fiesta | Mal eine Party · eine Party | パーティーを描いて · パーティー | Desenhe uma festa · uma festa |
| 53 ⚑ | Draw a rocket · a rocket | Bir roket çiz · bir roket | Dibuja un cohete · un cohete | Mal eine Rakete · eine Rakete | ロケットを描いて · ロケット | Desenhe um foguete · um foguete |
| 54 ⚑ | Draw an alien saying hi · an alien saying hi | Merhaba diyen bir uzaylı çiz · merhaba diyen bir uzaylı | Dibuja un extraterrestre que saluda · un extraterrestre que saluda | Mal ein Alien, das Hallo sagt · ein Alien, das Hallo sagt | あいさつする宇宙人を描いて · あいさつする宇宙人 | Desenhe um alienígena dando oi · um alienígena dando oi |
| 55 ⚑ | Draw today's to-do list · today's to-do list | Bugünkü yapılacaklar listeni çiz · bugünkü yapılacaklar | Dibuja tus pendientes de hoy · tus pendientes de hoy | Mal deine To-do-Liste für heute · deine To-do-Liste für heute | 今日のやることリストを描いて · 今日のやること | Desenhe sua lista de tarefas de hoje · suas tarefas de hoje |
| 56 ⚑ | Draw something that smells nice · something that smells nice | Güzel kokan bir şey çiz · güzel kokan bir şey | Dibuja algo que huele rico · algo que huele rico | Mal etwas, das gut riecht · etwas, das gut riecht | いいにおいのするものを描いて · いいにおいのするもの | Desenhe algo cheiroso · algo cheiroso |
| 57 ⚑ | Draw your favourite game · your favourite game | En sevdiğin oyunu çiz · en sevdiğin oyun | Dibuja tu juego favorito · tu juego favorito | Mal dein Lieblingsspiel · dein Lieblingsspiel | 好きなゲームを描いて · 好きなゲーム | Desenhe seu jogo favorito · seu jogo favorito |
| 58 ⚑ | Draw a book you like · a book you like | Sevdiğin bir kitabı çiz · sevdiğin bir kitap | Dibuja un libro que te gusta · un libro que te gusta | Mal ein Buch, das du magst · ein Buch, das du magst | 好きな本を描いて · 好きな本 | Desenhe um livro de que você gosta · um livro de que você gosta |
| 59 ⚑ | Draw the best part of today · the best part of today | Bugünün en güzel anını çiz · bugünün en güzel anı | Dibuja lo mejor de hoy · lo mejor de hoy | Mal das Schönste an heute · das Schönste an heute | 今日いちばんよかったことを描いて · 今日いちばんよかったこと | Desenhe a melhor parte de hoje · a melhor parte de hoje |
| 60 ⚑ | Draw a little thank-you · a little thank-you | Küçük bir teşekkür çiz · küçük bir teşekkür | Dibuja un pequeño gracias · un pequeño gracias | Mal ein kleines Dankeschön · ein kleines Dankeschön | ちいさな「ありがとう」を描いて · ちいさな「ありがとう」 | Desenhe um obrigado bem pequeno · um obrigadinho |

## 1.0.14 Psst+ strings (owner picks 1A 2A, "Psst 1.0.14 Round" page, 29 Dec 2026)

Psst/Live/PsstPlusSheet.swift: Stop sharing (1A) and Get your own Psst+ (2A). Same terms as 1.0.13's Psst+ for two ("Psst+ from %@", "Also for", "No one"); Psst+ stays Psst+. The date is iOS's abbreviated date in each language. Every row is ⚑: no native speaker has read these yet.

| English | tr | es-419 | de | ja | pt-BR |
|---|---|---|---|---|---|
| Stop sharing ⚑ | Paylaşmayı bırak | Dejar de compartir | Nicht mehr teilen | 共有をやめる | Parar de compartilhar |
| Stop sharing Psst+ with %@? ⚑ | Psst+ artık %@ ile paylaşılmasın mı? | ¿Dejar de compartir Psst+ con %@? | Psst+ nicht mehr mit %@ teilen? | %@とのPsst+の共有をやめますか？ | Parar de compartilhar o Psst+ com %@? |
| %@ loses Psst+. You can choose someone again from %@. ⚑ | %1$@ artık Psst+ kullanamaz. %2$@ tarihinden itibaren yeniden birini seçebilirsin. | %1$@ pierde Psst+. Podrás elegir a alguien de nuevo a partir del %2$@. | %1$@ verliert Psst+. Ab dem %2$@ kannst du wieder jemanden auswählen. | %1$@はPsst+を使えなくなります。%2$@から、また誰かを選べます。 | %1$@ perde o Psst+. Dá para escolher alguém de novo a partir de %2$@. |
| %@ loses Psst+. ⚑ | %@ artık Psst+ kullanamaz. | %@ pierde Psst+. | %@ verliert Psst+. | %@はPsst+を使えなくなります。 | %@ perde o Psst+. |
| Couldn't stop sharing. Try again. ⚑ | Paylaşım durdurulamadı. Tekrar dene. | No se pudo dejar de compartir. Inténtalo de nuevo. | Teilen konnte nicht beendet werden. Versuch es nochmal. | 共有をやめられませんでした。もう一度試してください。 | Não deu para parar de compartilhar. Tente de novo. |
| Get your own Psst+ · %@ ⚑ | Kendi Psst+'ını al · %@ | Consigue tu propio Psst+ · %@ | Eigenes Psst+ holen · %@ | 自分のPsst+を購入 · %@ | Compre seu próprio Psst+ · %@ |
| Keeps Psst+ for good, even if %@ shares theirs with someone else. Then you can share yours too. ⚑ | %@ kendi Psst+'ını başka biriyle paylaşsa bile Psst+ hep senin olur. Sonra sen de kendininkini paylaşabilirsin. | Psst+ será tuyo para siempre, aunque %@ comparta el suyo con otra persona. Y luego podrás compartir el tuyo. | Psst+ bleibt für immer deins, auch wenn %@ es mit jemand anderem teilt. Dann kannst du deins auch teilen. | %@が別の人とPsst+を共有しても、Psst+はずっとあなたのものです。あなたも自分のPsst+を共有できるようになります。 | O Psst+ fica com você para sempre, mesmo se %@ compartilhar com outra pessoa. E aí você também pode compartilhar o seu. |
