# ForeverTrading

## v1.1.2027

Happy New Year and Merry Christmas! This version's number is for 2027.

**New**
- **Styles for the holidays** (Settings > General > Style): By season is the default now, in place of Dark. On the days of a holiday in the game's calendar the windows take its colours and a garland, on the other days they are dark as before: New Year's (Winter Veil), Lunar Festival, Love is in the Air, Noblegarden, Children's Week, Midsummer Fire Festival, Harvest Festival, Hallow's End, the Darkmoon Faire. Any of them can be chosen for good; Light and Classic stay where they were chosen.
- **Your own lots are not undercut** (Selling): the price proposed is that of the cheapest lot that isn't yours - the same, no copper less: at the same price the auction house sells the lot posted later first. Your own lots, your other characters' too, are left out, so posting several in a row no longer brings your own price down. When the cheapest lot is yours, a new one gets the fair price, between yours and the others'. Under your own lot with nobody else there is said before you post. The order book marks yours with a bar on the left; My auctions proposes posting again at the lowest price, and says how many of the others' are at the same price as yours. Thanks: kernelplv (#6).
- **TO VENDOR, a new signal** (Selling, the portfolio, Signals, tooltips, the marks in your bags): the auction house would bring no more than a vendor after its cut - or the item keeps coming back unsold, and the deposits of those lots and of the next one eat what a sale would bring over a vendor. How often it came back is told by the letters in your mailbox; a sale begins the count anew. When only today's price is low, it says HOLD. Thanks: kernelplv (#6, #8).
- **Font and text size** (Settings > General): the game's narrow Arial, the game's own font or Sofia Sans; letters normal, larger, largest.
- **A New Year's card**: the first time you open the window, up to January 14. Again: the envelope at the top of the window, or /ft newyear.

**Fixes**
- **Items in your bags**: the game could block using them (a campfire, food, a recipe) and name ForeverTrading, until a /reload - after a Shift+click on a stack and a visit to the bank. It was so since 1.1.5: the addon stood in for a function of the game's; now it only follows it. In 1.1.7 we wrote this was fixed, but the cause was another one. If that window shows up again, please send the line "The game blocked..." from your chat.
- **Item versions** (gear "of the Monkey", "of Nature Protection"), more on 1.1.7: while the game is still loading it, it no longer takes the price of another version, nor do two versions share a row in your bags; once you post it, the price of your version is read again at once; what you sold of it no longer goes into the deals journal as an unknown item. Thanks: nabokov93 (#14).
- **The deals journal** counted a sale twice when the buyer's name came a moment after the letter, took a sale of several for one, could miss one of several alike sold within minutes, and of a letter with several stacks counted the first (200 bought as 20, 27 back as 20). What was counted twice in the last 30 days is put right by itself; how many were written down before stays.
- The carry list (deals between the houses): an item leaves it once you have listed all you brought. It never did.
- Good deals no longer offer the lots of your other characters: they can't be bought.
- **The portfolio, the bank and the mailbox**: something taken out of the bank or a letter just before the window was closed (within half a second) was counted twice, something put into the bank then was missing - until the next visit.
- An item nobody lists any more could look listed, at its old price, the next day or after a /reload. The last whole scan decides now: no signal to sell it at that price, no deal with it.
- My items: with more than a hundred of them some could be left unread - the auction house may take only so many searches a minute. It waits now and asks for the same item again.
- The order book is read again right after a purchase, or when the price isn't available any more: it went on showing the lots bought for a few seconds.
- The price exchange: when messages were lost on the way, what came counted as a whole scan, and the missing prices (or days of history) were never asked for again; a message that came twice took the place of prices still to come. Of a newer version heard of from other players only its number is shown in your chat.
- After a deep scan an item that comes in versions could go back to the price of a dearer version.
- An item could show without its name, as [], in chat ("Undercut: [] - yours..."), in My auctions and in the questions: the game may not have loaded an item that isn't in your bags yet.
- Gear that had sold out and was listed again could keep its old price for two minutes: opening it reads the price at once.
- The sides of buttons and frames could vanish at some sizes and places of the window.
- What's new could be taller than a small screen, its buttons past the edge.
- Sofia Sans, the addon's own font, could fail to load after the game was started: the narrow Arial showed in its place.
- The warning of a price under the fair one had a plus before its percent.
- Settings > About had an empty space in it, its buttons in two rows.

С Новым годом и Рождеством! Номер версии — в честь 2027 года.

**Новое**
- **Праздничные стили** («Настройки > Общие > Стиль»): теперь по умолчанию «По сезону» вместо «Тёмного». В дни праздника из календаря игры у окон его цвета и гирлянда, в остальные дни они тёмные, как раньше: Новый год (Зимний Покров), Лунный фестиваль, Любовная лихорадка, Сад чудес, Детская неделя, Огненный солнцеворот, Неделя урожая, Тыквовин, Ярмарка Новолуния. Любой из них можно выбрать насовсем; «Светлый» и «Классический», если вы их выбирали, остаются.
- **Свои лоты не перебиваются** («Продажа»): предлагается цена самого дешёвого чужого лота — ровно она, а не на медь ниже: при равной цене аукцион первым продаёт лот, выставленный позже. Ваши лоты, в том числе других ваших персонажей, не в счёт, поэтому несколько выставлений подряд больше не сбивают цену вам самим. Если дешевле всех ваш лот, новый получает справедливую цену — между вашим и чужими. Если цена ниже вашего же лота, а чужих дешевле нет, аддон скажет об этом до выставления. В стакане ваши лоты отмечены полоской слева; «Мои лоты» советуют перевыставлять по самой низкой цене и показывают, сколько чужих стоит по той же цене, что ваш. Спасибо: kernelplv (#6).
- **Новый сигнал «ТОРГОВЦУ»** («Продажа», портфель, «Сигналы», подсказки, значки в сумках): аукцион за вычетом комиссии даст не больше торговца — или предмет раз за разом возвращается непроданным, и залоги за эти лоты вместе со следующим съедают выгоду перед торговцем. Сколько раз он вернулся, аддон узнаёт из писем в почтовом ящике; после продажи счёт начинается заново. Если низкая только сегодняшняя цена, сигнал — «ДЕРЖАТЬ». Спасибо: kernelplv (#6, #8).
- **Шрифт и размер текста** («Настройки > Общие»): узкий Arial, шрифт игры или Sofia Sans; буквы обычные, крупнее, самые крупные.
- **Новогодняя открытка**: при первом открытии окна, до 14 января. Показать ещё раз: конверт вверху окна или /ft newyear.

**Исправления**
- **Предметы в сумках**: игра могла до /reload блокировать их использование (костёр, еду, рецепт) и называть причиной ForeverTrading — после Shift+клика по стопке и похода в банк. Так было с 1.1.5: аддон подменял функцию игры, теперь он её только слушает. В 1.1.7 мы написали, что это исправлено, но причина была другой. Если такое окно появится снова, пришлите, пожалуйста, строку «Игра заблокировала…» из чата.
- **Версии предметов** (экипировка «…обезьяны», «…с защитой от сил природы»), продолжение 1.1.7: пока игра загружает такой предмет, он больше не берёт цену другой версии, а две версии не сливаются в одну строку в сумках; после выставления сразу перечитывается цена вашей версии; её продажи больше не попадают в журнал сделок как неизвестный предмет. Спасибо: nabokov93 (#14).
- **Журнал сделок** считал продажу дважды, если имя покупателя приходило чуть позже письма, продажу нескольких штук принимал за одну, мог пропустить одну из одинаковых продаж с разницей в пару минут, а в письме с несколькими стопками считал только первую (200 купленных как 20, 27 вернувшихся как 20). Удвоенное за последние 30 дней исправится само, записанное раньше количество останется прежним.
- «Список закупки» (сделки между аукционами): предмет уходит из него, когда вы выставили всё привезённое. Раньше не уходил.
- «Сделки» больше не предлагают лоты других ваших персонажей: купить их нельзя.
- **Портфель, банк и почта**: если забрать вещь из банка или письма и сразу, в пределах полусекунды, закрыть окно, она считалась дважды, а положенная в банк пропадала из портфеля — до следующего визита.
- Предмет, который никто больше не продаёт, на другой день или после /reload мог выглядеть выставленным по старой цене. Теперь решает последнее полное сканирование: сигнала продавать по этой цене и сделок с таким предметом нет.
- «Мои предметы»: если их больше ста, часть могла остаться непрочитанной — аукцион может принимать лишь ограниченное число запросов в минуту. Теперь аддон ждёт и спрашивает о том же предмете ещё раз.
- Стакан перечитывается сразу после покупки или когда цена уже недоступна: раньше он ещё несколько секунд показывал купленные лоты.
- Обмен ценами: если часть сообщений терялась в пути, полученное считалось полным сканированием, и недостающие цены (или дни истории) больше не запрашивались; сообщение, пришедшее дважды, занимало место ещё не пришедших цен. Из сообщения другого игрока о новой версии в чат попадает только её номер.
- После глубокого сканирования предмет, у которого есть версии, мог вернуться к цене более дорогой версии.
- В чате («Вас перебили: [] — ваш…»), в «Моих лотах» и в вопросах вещь могла показываться как [] вместо названия: предмет, которого нет у вас в сумках, игра могла ещё не загрузить.
- Экипировка, которую раскупили и выставили снова, могла до двух минут показывать прежнюю цену: теперь цена читается сразу, как вы откроете предмет.
- Края кнопок и рамок могли пропадать при некоторых размерах и положениях окна.
- «Что нового» могло не поместиться на небольшом экране: кнопки уходили за край.
- Sofia Sans, собственный шрифт аддона, мог не загрузиться после запуска игры: вместо него показывался узкий Arial.
- В предупреждении о цене ниже справедливой перед процентом стоял лишний плюс.
- В «Настройки > О аддоне» было пустое место, а кнопки стояли в два ряда.
