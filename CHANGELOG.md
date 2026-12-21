# ForeverTrading

## v1.1.7.1

**New**
- **Item versions**: gear with a random enchantment ("of the Monkey", "of Nature Protection") has each version at its own price, history and order book - in the portfolio, on the Selling page, in your auctions (undercut only by lots of the same version), on the bag marks, in the tooltip (your version's price, then "Any version: from ...") and in the calculator. The game tells an item's version at the auction house; a version never seen there has no price rather than another version's. The Market list, the deals and the price exchange stay by item. Thanks: nabokov93 (#14).
- **Items you never sell**: on the Selling page right-click an item (or press Never sell in its form) - it leaves the Selling page, the sell signals and the bag marks, all its versions, and can't be posted; the portfolio still counts it. "Hidden: N" above the list shows them, to bring one back. Thanks: kernelplv (#10).
- **Deals between the houses: where you buy** (Signals > Deals > Between houses > Buy at): Both, Blackwater (to sell at your faction's) or your faction (to sell at Blackwater). Kept between sessions. Thanks: limonlim (#12).
- **Search by Shift+click**: Shift+click an item - in your bags, a profession window, a chat link - and its name goes into the Market's search box, as at the game's auction house. The calculator, when open, takes it first.
- **Settings > Thanks**: limonlim.

**Changes**
- **Crafting: risk and price jumps** (1.1.7.1): in Signals > Worth crafting a profitable recipe on a shaky market (more sellers, flooded, the price falling) is no longer under Hold / avoid - it has its own part below the sure ones, Craft at risk, tried at the price its risk points to: CRAFT/RISK - still a profit there, RISK - a loss; its tooltip gives the price it is profitable above. When today's price is a jump, the profit is counted at the fair price, and the item's tooltip, the Signals row and the Craft page say so; the Craft page's item price is today's at the auction house (it showed the fair price).
- The tab on the game's auction house window reads FT (FT 42% while scanning): short, at the end of the row after other addons' tabs.
- Buying takes no more than others sell (your own lots can't be bought), as the game's window does; fewer than you asked for is said in the question.
- A blocked action is named in chat; it and failed purchases are kept for a report.
- What's new shows the new things.

**Fixes**
- The game could block using items from your bags at the auction house (learning a recipe, eating) after ForeverTrading: its tab was in the auction house window's own list of tabs. Now it isn't.
- Market overview: a scan that read only a part of the auction house (cut short, or another search's list in its way - the game's favorites, another addon's) dropped the chart of listed value to nothing, took everything else for gone and put off the next full scan. Its prices are kept now, but it doesn't count as a whole scan - yours, Auctionator's or one received in the exchange; the dips already saved leave the chart by themselves. The Listed value card counts items when a scan has no auction count (it said "— auctions"). Thanks: nabokov93 (#13).
- Buying: "the price isn't available" when the order book asked for more than others sell (your own lots were in it); "no auction to buy out" when the version of gear the last scan knew had sold - it is looked up by name now; auctions of several copies were passed over.
- Posting: the versions of an item in your bags went as one row and were posted at one price - each version is its own row now (several at once only of one version). When one copy of a posting of several was bought, the rest couldn't be taken off (read as sold) - now they can.
- With ForeverTrading in place of the auction house window, a right-click on an item in your bags put it into the hidden window unseen: it opens on the Selling page now.

**Новое**
- **Версии предметов**: у экипировки со случайным зачарованием («…обезьяны», «…с защитой от сил природы») у каждой версии своя цена, история и стакан — в портфеле, на «Продаже», в ваших лотах (перебить могут только лоты той же версии), на значках в сумках, в подсказке (цена вашей версии, ниже «Любая версия: от …») и в калькуляторе. Версию предмета называет игра у аукциона; у версии, которая там не встречалась, цены нет — чужая не подставляется. Список «Рынка», сделки и обмен ценами остаются по предмету. Спасибо: nabokov93 (#14).
- **Предметы, которые вы не продаёте**: на «Продаже» правый клик по предмету (или «Не продавать» в его карточке) — он уходит со страницы «Продажа», из сигналов продажи и со значков в сумках, со всеми версиями, и выставить его нельзя; в портфеле он остаётся. «Скрыто: N» над списком показывает такие предметы, чтобы вернуть нужный. Спасибо: kernelplv (#10).
- **Сделки между аукционами: где покупать** («Сигналы > Сделки > Между аукционами > Где покупать»): везде, в Черноводье (продавать у своей фракции) или у своей фракции (продавать в Черноводье). Выбор запоминается. Спасибо: limonlim (#12).
- **Поиск по Shift+клику**: Shift+клик по предмету — в сумке, окне профессии, ссылке в чате — вставляет его название в поиск на «Рынке», как у аукциона игры. Если открыт калькулятор, предмет уходит в него.
- **«Настройки > Благодарность»**: limonlim.

**Изменения**
- **Крафт: риск и скачки цены** (1.1.7.1): в «Сигналы > Выгодно крафтить» прибыльный рецепт на шатком рынке (больше продавцов, завал, цена падает) больше не в «Держать / не крафтить» — у него свой блок ниже надёжных, «Крафт с риском», и он проверен по цене, на которую указывает риск: КРАФТ/РИСК — там всё ещё прибыль, РИСК — убыток; в подсказке — цена, выше которой крафт в плюсе. Если текущая цена — скачок, прибыль считается по справедливой цене, и об этом сказано в подсказке предмета, в строке «Сигналов» и в «Крафте»; цена предмета в «Крафте» — текущая цена аукциона (была справедливая).
- Вкладка на окне аукциона игры подписана FT (во время скана — FT 42%): короткая, в конце ряда после вкладок других аддонов.
- Покупка — не больше, чем продают другие (свои лоты купить нельзя), как в окне игры; если купится меньше, чем вы хотели, это сказано в вопросе.
- Заблокированное игрой действие называется в чате; оно и неудачные покупки сохраняются для отчёта.
- «Что нового» показывает новинки.

**Исправления**
- Игра могла блокировать использование предметов из сумок у аукциона (изучить рецепт, поесть) после ForeverTrading: его вкладка была в собственном списке вкладок окна аукциона. Больше её там нет.
- «Обзор рынка»: скан, прочитавший только часть аукциона (прерванный или подменённый чужим поиском — избранным игры, другим аддоном), ронял график стоимости лотов до нуля, считал всё остальное снятым и откладывал следующий полный скан. Теперь его цены сохраняются, но целым сканом он не считается — свой, Auctionator или полученный по обмену; уже сохранённые провалы уходят с графика сами. Карточка «Стоимость лотов» показывает число позиций, если скан не считал лоты (было «— лотов»). Спасибо: nabokov93 (#13).
- Покупка: «цена недоступна», когда из стакана запрашивалось больше, чем продают другие (в нём были ваши лоты); «нет лота с выкупом», когда версия экипировки из последнего скана уже раскуплена — теперь предмет ищется по названию; лоты на несколько штук пропускались.
- Выставление: версии предмета в сумках шли одной строкой и выставлялись по одной цене — теперь у каждой версии своя строка («сразу несколько» — только одной версии). Если из лота на несколько штук купили одну, остаток нельзя было снять (считался проданным) — теперь можно.
- Когда ForeverTrading открыт вместо окна аукциона, правый клик по предмету в сумке незаметно отправлял его в скрытое окно — теперь он открывается на «Продаже».
