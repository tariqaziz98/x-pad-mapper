/// The shapes behind the line drawing. Made by measuring "Xbox Elite Controller" and drawing it again with lines.
/// "Xbox Elite Controller" (https://skfb.ly/6UKzY) by Rusfort is licensed under Creative Commons Attribution (http://creativecommons.org/licenses/by/4.0/).
/// The Xbox logo is a trademark of Microsoft. This data is packed: three letters hold one coordinate from -8 to 8.
enum OutlineData {
    /// The body: 30 rows of 80 distances from a curved middle line.
    static let hull = [
        "kL8kdEkyXlNGlvKmavnSoognqE2rOorl6ryZsFNseas-wtcNtwst4TuKjuI8tArrl8qeCpqCpCqoi3oInnx0nY3nBZmvrmh4mXImPRmKAmHHmGdmIDmL7mSCmaemlkmztnFanbbn2toYgpCRp1iq0Dr-ytTtus6wDwwh-uyVrV-o2rnh4mjV",
        "lyulPBkzhkdjkL9j-CjzJjqgjjsjenjbHjZDjYXjZDjbHjenjjqjqbjzLj-MkOvkf_k1blQUlyjmeGnVwojfqG4rPXrmLryfsFasfBs_FtaQtt5t4auK4uGms-brk6qbLpmnpAnoinoJMnxMnXanANmuqmg0mWEmOSmJHmGRmFnmHLmLAmRE",
        "mZcmkYmyTnD1nZtn0zoWRo_4pzmqy4r-StTmutDwBJwbLuworbVo5OniXmkhl05lRbk1xkf1kOfkAuj1ojsvjl4jg0jdUjbRjamjbTjdZjg9jmEjs6j1vkA3kL8kdEkyXlNGlvKmavnSoogmqE2rOprl5ryZsFNseas-wtcNtwtt4SuKiuI-",
        "tAqrl8qeCpqDpCqoi3oImnx0nY3nBZmvrmh4mXImPRmKAmHHmGdmIDmL7mSCmaemlkmztnFanbbn2toYgpCRp1iq0Dr-ytTuus6wDwwh_uyYrV8o2rnh6mjUlyulPBkzhkdjkL9j-CjzJjqgjjsjenjbHjZDjYXjZDjbHjenjjqjqbjzLj-M",
        "kCrkTSkoBlCIljlmPPnHQoUcp9JrMxrjbrxMsEssczs94tc8tz4t5UuMYuPitEhrp6ql0px3pHuolOoJ5n1UndVnFRmzZmlxmbCmS-mNbmKUmJlmLMmPHmVXmeDmphm4QnK6niVn_cojYpO_qCvq_6sHHtYLuuMwJKwutuxmrD3os3nZUmYB",
        "lnjlFCkqqkV-kFcj3UjrjjjDjcejXZjT7jR2jRGjRujTpjXAjb1jiVjqwj1Yj4SkH5kbhk0UlUEl9qm0SoA5ps5rF0rgbruIsCLsacs76taNtzpt87uOouQOtIMr1yqzYp9spROotdoSdn9XnkhnMgm6amsmmhvmZkmT5mQomPzmRWmVTmbz",
        "mk-mxKnA_nVTnvBoPLo2rplwqbxrYEsaBtjOu39wUiwxCui7qtsoJfmtvl3KlSxk1CkbNkIQj8BjwxjkDjbJjU9jQCjMsjKujJ-jKdjMMjPSjTzjZ4jhxjrwj04kDskWPktglK4lxymlnnsjpVDq7BrgTrsMr_nsYSs5ltZNtzIt6luJ0uWI",
        "tUssKZrLAqTfpnapFqoo6oLqnuBnWInD1m1WmqMmiDmcmmZhmY0mafmeqmlimvgm80nN3njln_PoiIpNCp_eq3brx0stFtuovFDweTwm5uIlqFsnOSl2llWhlDmkrEkO-j5xjw8jsjjigjZujTujPCjLqjJmjI6jJXjK-jN7jSQjYAjfijpC",
        "jtxj7wkNGkitk-ZljkmSUnNioq0qdLrYiro0r7_sVps2vtYEt1PuHUuWtunntp8sl7ru3q7nqS_prmpBDoZen6MniZnPbnAcm1CmssmnCmkBmjwmmQmrLmygm8_nLDnc4nzUoP1oz4pgKqTsrLTsCus4lt2ZvQlwjfwbttzZpo0m2ZlxEldO",
        "lOQk2PkXVj7KjtEjohjfKjWgjQjjL3jIIjFijEfjE1jGVjJEjNDjShjZsjinkA8kO0kflk0glPEluAmSWnHnoZup80q88rXKruYsLuswotVit9auo6u7IvGwuH9tDuse1r4YrBsqDwpQFopWoMgn1cniUnS1nHFm-bm4Qm0jmy7mz1m4WnAK",
        "nK6nZHnrFoBeodmpAxprgqcvrRSsFPs5bt7rvbCwtOwvOueqqmxoF5nGUmh2mCUlkmlFYkkZkLgj99jyvjp4jinjdTjaxjaBjY2jYwjaHjcnjgZjlsjstj1rla1ltRmDzmgBnBQnnaohnpvpqwarYerw3sBhsQysmjtF7th9uAGuozu7SvPW",
        "ukVtfOtM1srirY3qSEpiEo8GofwoJjn2znm3naanRcnLgnH-nE8nC4nFAnLinWRnkVn15oLoomYpHHpt_qaorK2r8xs2PuDDvf7w1NxgmwXdtV2q95plfofkno7m_smeSmAdlnAlU1lG_k7mkxxkqZkmtkmXklMkkxkmhkqIkvik2xlAFlL5",
        "mxAnKQnrUoWUpMlqd6sTitqnuIFuURuSLuHOuAot-Kt8ht27uFRumtu1LvMbu0ztvStndtF6rmfqgHpwzpJMorGoUgoBunxOnjInYVnROnMpnKdnORnVcnYanfynsfn8zoRQoqLpIApq0qTLrA9r2Cs4-uKfvf8wzdx9NyBswTUuKIsccrDy",
        "p-JpG2oZ2n1enXLm9wmo0mXvmKEl_Ml2hlwWlsvlrUlsIlvml2NmAImNFmdIngqn_UonnpdGqmisXYuVXvFGvlmwttwh4vcnu3luhCuLjt6BuK8uwou1WvKru3FtvPtrMtO7rx9qj8pu7pItosUoV6oCQnxNniwnYZnS1nQvnTlneDnnTnkv",
        "nm8nxvoBEoUYor6pHypoSqOsq9Cr22s8_uLlvfDwyayCLy2hySpwwpvQMt6VsuZruKq2HqDZpViosqoJknsvnVgnDCm0fmpemiCmdsmcBmc7mgmmoZm1MnIQnzyoUKo_Ap3UrEZsxruZqu06vpNxoGxWTvnfu8Quq4uZduMCuZTuzduznvMh",
        "upVthUtkGtLMryXqcUpiko_MomRoQwn8YnrUnfqnafnZfnaind4niinhvndfnh-ntzn9ooQyonXpBspgoqHLq3mry6s3auD3vYBwu1yAhzJKzk6yzsxpAwkyvhjugUtiKslTrp8qxAp8BpN6on-oJrnx0nfXnRknIEnCgnAsnCQnG2nOqnc3",
        "oBLoaHpBAp4brA8sgIuDCuosvO0xEgxXTv7kvIhuxSueruNduLnujCu6CvE1t-MtQ4teWsz8rbYqMUpY1o4gofZoI0n0unknncZnaNnY5nW5nSlnMcnIBnK_nUrnhfnwroCDoWcovIpPBp3zqpArjGsmttzMvG7wgAx4qzH80G50RvziCyrj",
        "x40w_Ov-1u7yt5Ys3Wr0qq1np_tpUDoxboWQoBXnx9nnLngtnejngwnnBnxSoPmohqo-HppYqmPr2dtYvubFuyavsxwcav-NvLQukhuJ1txTtq5uZKu_kub9tT7tVVtNrsCfqzup6LpTio1ToZ-oB8ntxndznS6nJ3nBMm5emypmvmmyWm5T",
        "nBznLhnX4nnln8XoXEo4cpglqQRrJEsL6tYBurTwETxh4y7l0EW01Q0y50Krzhly0ex65w36vy-utqtjtsXnrTeqbqpvJpMMoxKocnoNcoC6n8hn6Rn8goDjocSonNo4HpQCpz4qlcrtEtB8t4CuSruuWu40urYuWnuCCtqutk-uRwuewtt-",
        "tY5tW7sWWrDpqNJplDpCvoiSoERnqhnU0nC6mz-mnHmeFmZCmW3mXkmZzmdhmj7ms2m6DnL3nhkn8gocXpCxpw0qn5roqsy-uFgvddw53ybjzwz0pS1IA09M0dGz4szMGyS0xRRwMZvAEtsRsd2rcWqnUp9PpcfpDWoweoi-oZ9oU1oTaoV8",
        "okYoq_o0spB1pUips0qOTrEasIKs7QtV1tjIto1tq9tsItt1t0NuFtuBZtuVteAsh-rLzqNmpjHo6woUpny7nWOm-umrxmcemQCmGnl_6l7Kl5Dl5Ul7Dl_1mIemTFmgzmyjnGvngDn-coi9pO6qDNrAtsHhtW6uskwFyxmAzGs0HC0q106o",
        "0tn0R1zvUzEIyNIxNNwC4utltaMsSprXVqnBqAipiZpLNo53otkolqohpohToj1ooDov9o7ipK8peYp0NqNdqw5rbRr_msaUsvztCptU6tnmt35uEOuAStfIsl4rbXqaupnko4LoMvnoTnKCmwzmcXmLQl9Flynlq7llFlh6lhwli8llylr2",
        "l0kl-MmK8mb6muwnGtnjroFmou2pfSqYYraEsj0t0kvJwwkGyFMzO_zxX0JW0Qg0DwzpXzJByfdxpLwk-vT1uBis4cr6FrGBqbcp5Jpd8pIyo44otlomfojSodYoeSoivoqzo2bpGKpaFpwFqHQqhjq94rZHryasKqsjos8WtPHtaytYxsxQ",
        "ryXq2uqABpJdoW4nsknK2muamXkmFcl15lqeliMla9lWFlUalUPlU3lX8leDllhluRl60mK6mcWmyvnN6nswoSzo-wpyeqt0rwis58uIlvcUw1_x_Syidy46zKZzNvy_Lyl3yGyxcHwhmvZJuNHtGysJDrUZqohqEfpnTpP9o9rov0omAof7",
        "oQboOzoQLoUnocHomwo1IpHopdOp1IqPbqrPrG-rh0r8lsXlsrVsw8so0sNRragqfEpiaoq1n9HnYKm5_mgamMel6ylszlixlZklSdlOplM5lLelMElPglVQlbplj7lv6l-2mO4mjAm8JnYKn6FohrpPcqEAq_Br_1tF6uQkvb9waCw-TxUk",
        "xoRx0_x0TxiuxKNwpev6Au8Jt41s4qr_KrNTqjCp_spidpKlo3YooWodBoVIn55n3In3En5sn_DoHJoR9of4oxXpGNpeMp5IqWfq1HrUIrzEsKasQIsCurk_q4Wp_tpIIoZFnxdnPkmykmaVmHKl1OloMleSlUolN0lKLlIKlGilG6lJylO7",
        "lVElcjlm1l0VmDrmVUmrdnFQni4oF8ouEpb2qPFrHLsDLtAot6Hup6vMJvizv2GwFdwOOwGHvy0vYauxmt9ztEpsNcrbMquzqIZpnppMEo1KoidoTeoH5n_cnYEnU_nUTnV-naBngknpnn1MoDjoU8opipBYpcnp64qbSq8rrXmrhYrWpqzM",
        "qJ3pehoymoKLnl0nF_mq-mTpmBTlwjljIlZQlQrlJolE5lCjlBjlBllDLlG9lM3lUFlcyloAl2KmGfmZfmwUnKvnpMoMLozppfaqOaq-WrsasWPs6YtWqtq7t9JuLluVruTiuDitsAtL3sjCr1-rJTqflp5_pY7o8Voj7oPYn-Xnwknltndm",
        "mrPmoYmnkmovmr8mxQm4xnCmnO4ndwnvdoENocPo3hpVup2SqSPqenqbdp9_pYSo2loTgnxHnRlm1VmdEmHkl1nlmwlZplPAlHAlAnk7fk4Ik2uk24k4Sk7Bk_hlF-lOJlX_lkAlynmDumXqmu5nJmnn6oJootypSop2EqW0q0zrPfrkqr05",
        "sFlsREsWEsUGsFTrvarVGq2iqVBpyypR7ozsoYqoA9nsgnbJnMonAvm3VmwNl1Alyflxslyol1Ql5ol_0mH_mSQmewmtvm_bnUDnrroGRojco8spJMpNao7xoayn-wnjWnIEmuemW6mBulvLle5lRJlFok73kz6ktzkpTkmLkkYkkEklQkn0",
        "krvkxLk4TlBNlL-lY3loGl52mOVmlom_onbnn3-oTKoshpD6pZOprzp6WqGAqT-qbKqYiqTXqFVpxJpa4pDRoqwoSCn59njNnOSm7fmrAmc3mQ8mHHl_Pl5Ok3Tk1Bk0Ek0mk2kk6Dk_ElFrlOClYVlkwlzcmEmmYVmubnFfnYPnixnpfngS",
        "nIWmyEmdvmJhl2KlkJlTjlEwk3uksWkiwkavkUJkO9kLGkIlkHNkHEkINkKjkOQkTQkZxkh6kryk3elFVlVcln2l8XmSKmoEm9NnRFnjrn0woDvoP7oZAogRop9or5oipoZSoLtn5fnmEnSynAHmuVmdfmNnl-1lxOlkulZVlPblHJlAXk7B",
        "j0YjyvjyIjycjz7j2pj6rkADkG0kPHkY_kkgkxqlAOlPYldhloZlw-l3mlyyljplTAlE1k3Fkp9kd2kSpkIhj_jj3ojw5jrOjmsjjKjgljfHjeljfFjgnjjJjm4jryjyDj5okCwkNykawkpzk7ClOQlg2lwrl_PmNjmbEmnQmxPm4hm9TnA1",
        "nFOnCtm20mqMmc1mMwl7slrDlbalNBk_8k0LkpnkgHkXNkO9kHbkAuj7nj3dixeiwMiwHiw1iyMi0Di2oi6Oi-rjDzjJkjQXjX7jfhjmyjt3j07j8KkA7j-wjzujoYjfbjXOjPwjJJjDLi9zi5Gi1Lix6ivLitOir-irWirYisLitriv0iy6",
        "i21i7qjBhjIYjQ9jbPjmhjz4kC6kTokkKkx2k9ulJAlS0lamlgMljplk8llUlmyliplU8lFEk3TkpYkbHkNOkAHj0Ajo8jfHjWSjOTjHhjCHi8_i4ai1rizuhkPhilhhxhhxhiGhizhjohkYhlJhmdhoZhqghsdhvNhy2h1yh4Ih47h5Zh3l",
        "hwlhrchnYhjrhgtheWhcZhazhZnhY7hYihYahYuhZXhaVhblhdUhfghiMhljhpQhtghy2h5YiAviISiQtib1iovi1ojDhjSQjgVjsUj1_j9_kDakGXkHokIMkKqkG0j48jnbjWRjHbi6JiuBii8iZAiQGiIKiBAh66h1hhw-htRhqehoZhmd",
        "gTzgSvgR2gQvgOngNKgNEgNIgNWgPBgRVgRXgPUgOjgPFgNFgJjgF-gDNf_9f9Xf8-f9Df85f8yf80f9Af9Wf93f-gf_PgADgA-gB7gC5gD-gFRgG3gI3gLPgNygQ0gUpgY7gc4ggrglxgtbg3GhAZhJ6hVqhh8hrmhzuh9AiENiILiM4iRy",
        "iXRiWfiMbiAMhv9hf4hRwhF4g8Eg0IgtygoigkqgjAgg1geJgbxgZogXZgVVf1yf1vf1jf1Cf0bfzzfzXfzWfzwf0Sf0hf0Yfz8fzLfyJfxJfv5fukftXfs4ftJftpfuTfu7fvYfvufwCfwXfwrfw9fxOfxdfxqfx0fx8fyDfyKfyTfycfyn",
        "fy3fzNfzgfzpfzsfz1f0Mf0yf1gf2hf3vf43f59f7Qf8pf9vf-0gAIgBigDPgELgEcgEUgC3gA9f-Wf7of5Zf31f2zf2Lf19f2Of2mf3Bf3If25f2gf2Jf15gVAgWPgX3gbCgfogjlglcglcgjkgfygcjgdFgg2gkqgoSguUg20g_thHShMf",
        "hOBhMZhJrhHWhFqhEPhCxhBJg_Zg9og72g6Eg4Xg2xg1SgzygyCgv5gtTgqQgmrgiUgdTgYcgUTgP9gJXf_Yfy1flcfXGfG2e2KenVeZqeMAeAdd3Qds7dhMdX_dXrdiSd0TeMLemqe_qfUefkjfwlf5ef_jgCYgCigDDgFSgIlgMTgQAgTE"].joined()
    static let middleY: [Double] = [-3.6285645e-08, 4.9637749e-06, -0.00021051838, 0.002101815, 0.017113368, -0.56239534]
    static let middleZ: [Double] = [5.048548e-08, -5.0562577e-06, 0.00013448202, -0.0016197148, -0.01535346, 1.6940221]
    /// Round parts: a foot and direction, then rings as [radius, height].
    static let round: [(String, [[[Double]]])] = [
        ("wWrh0ukHHgJvcKChGU", [[[0.55, 2.4622], [0.55, 2.8122]], [[0.55, 2.8122], [0.0, 2.8122]]]),
        ("v7BoPskzuhW7ch4hc-", [[[0.55, 3.8134], [0.55, 4.1634]], [[0.55, 4.1634], [0.0, 4.1634]]]),
        ("sHji2vn9KgEgcM-hQW", [[[0.55, 2.3471], [0.55, 2.6971]], [[0.55, 2.6971], [0.0, 2.6971]]]),
        ("v6MlNmrmagTlcONhRy", [[[0.55, 2.3772], [0.55, 2.7272]], [[0.55, 2.7272], [0.0, 2.7272]]]),
        ("kethqypzwf__cDngq7", [[[0.31, 1.8768], [0.31, 2.2268]], [[0.31, 2.2268], [0.0, 2.2268]]]),
        ("bhRhqypzwf__cDngq7", [[[0.31, 1.8768], [0.31, 2.2268]], [[0.31, 2.2268], [0.0, 2.2268]]]),
        ("f__mdqoRnf__c2Pidk", [[[0.52, 2.9377], [0.52, 3.2877]], [[0.52, 3.2877], [0.0, 3.2877]]]),
        ("QPXixNo-bf__cLXhLd", [[[0.27, 2.067], [0.27, 2.97], [0.3, 3.02], [0.4, 3.04]], [[0.4, 3.04], [0.655, 3.04], [0.6808, 3.0443], [0.7057, 3.0572], [0.7287, 3.0781], [0.749, 3.1063], [0.7658, 3.1407], [0.7785, 3.18], [0.7866, 3.2229], [0.7899, 3.2677], [0.7882, 3.3095], [0.7816, 3.3495], [0.7704, 3.3867], [0.7548, 3.4198], [0.7356, 3.4475], [0.7134, 3.4689], [0.689, 3.4831], [0.6634, 3.4896], [0.6375, 3.4882], [0.6122, 3.4789], [0.5885, 3.4621], [0.5673, 3.4384], [0.5493, 3.4086]], [[0.5493, 3.4086], [0.45, 3.36], [0.25, 3.325], [0.0, 3.31]]]),
        ("n63gKfg6nf__cEAgtI", [[[0.27, 2.4323], [0.27, 3.19], [0.3, 3.24], [0.4, 3.26]], [[0.4, 3.26], [0.655, 3.26], [0.6808, 3.2643], [0.7057, 3.2772], [0.7287, 3.2981], [0.749, 3.3263], [0.7658, 3.3607], [0.7785, 3.4], [0.7866, 3.4429], [0.7899, 3.4877], [0.7882, 3.5295], [0.7816, 3.5695], [0.7704, 3.6067], [0.7548, 3.6398], [0.7356, 3.6675], [0.7134, 3.6889], [0.689, 3.7031], [0.6634, 3.7096], [0.6375, 3.7082], [0.6122, 3.6989], [0.5885, 3.6821], [0.5673, 3.6584], [0.5493, 3.6286]], [[0.5493, 3.6286], [0.45, 3.58], [0.25, 3.545], [0.0, 3.53]]]),
        ("YFHf8-fvZf__cEIgt2", [[[1.24, 2.3], [1.24, 2.9]], [[1.24, 2.9], [1.2, 2.9]], [[1.2, 2.9], [1.05, 2.8531], [0.9, 2.8125], [0.75, 2.7781], [0.6, 2.75], [0.45, 2.7281], [0.3, 2.7125], [0.15, 2.7031], [0.0, 2.7]]])]
    /// Paddles, as two edges each. In this order: P3, P1, P4, P2.
    static let paddles: [String] = [
        "UxKfUCcjJUx_fHBcXkUzve6qcMWU2ZethcA3U58eidb5GU-WeXabzwVDmeNQbylVJreC2b04VQjd4Gb69VYKdrgcDuVgfdd4cQeVpgdOPcfYVzIc-icwfV9VcwldDgWIEcj6dV0WTRcWwdjcWe4cJbdsDWq1b_FdzIW3Fb3nd4zXDkbyXd8g" +
        "XQNbvgd-tXc8buNd_cXpubt9d_UX2dbuQd-3YDGbubd-iYPlbuFd-tYb1btYd_QYnybsdeAAYzZbrjeAvY-mbq2eBSZJVbqceBkZTibqdeB4ZdKbqkeCFZmKbqreCQZugbrHeC8Z2HbsJeEfZ8_bs-eF-aDEbtneHYaIUbudeJCaMubymeOJ" +
        "aQRb2HeSDaS7b5TeUeaUrcGGefYaVgcn8e-UUxKfWDclTUx_feOcwTUzvfoMc84U2ZfwYdIIU58f1zdR7U-Wf4wdbhVDmf3pdj-VJrfyidr5VQjfqsd1FVYKffmd_dVgffRoeL1VpgfASeY8VzIesZellV9VeWcewEWIEeBNe5QWTRdwzfDb" +
        "We4dnsfQhWq1dgLfaoW3FdaEfhuXDkdWEfmwXQNdTofpaXc8dSufqlXpudSzfqyX2ddTJfqZYDGdTXfqIYPldTEfqVYb1dSWfq4YnydRcfroYzZdQifsXY-mdP1fs6ZJVdPbftMZTidPDftGZdKdOxfs4ZmKdOhfsqZugdN-fsTZ2HdMbfrG" +
        "Z8_dK7fqGaDEdJgfpTaIUdINfosaMudDpfkhaQRc_2fgpaS7c9jfdOaUrc3dfT-aVgcxBfIA",
        "rO1fUCcjJrN_fHBcXkrMPe6qcMWrJlethcA3rGDeidb5GrBpeXabzwq8YeNQbylq2TeC2b04qvcd4Gb69qn0drgcDuqffdd4cQeqWfdOPcfYqM2c-icwfqCpcwldDgp36cj6dV0psucWwdjcphHcJbdsDpVJb_FdzIpI5b3nd4zo8abyXd8g" +
        "ovxbvgd-tojCbuNd_coWRbt9d_UoJhbuQd-3n84bubd-inwabuFd-tnkKbtYd_QnYMbsdeAAnMlbrjeAvnBYbq2eBSm2qbqceBkmsdbqdeB4mi0bqkeCFmZ0bqreCQmRfbrHeC8mJ3bsJeEfmDAbs-eF-l87btneHYl3qbudeJClzQbymeOJ" +
        "lvub2HeSDltEb5TeUelrUcGGefYlqecn8e-UrO1fWDclTrN_feOcwTrMPfoMc84rJlfwYdIIrGDf1zdR7rBpf4wdbhq8Yf3pdj-q2Tfyidr5qvcfqsd1Fqn0ffmd_dqfffRoeL1qWffASeY8qM2esZellqCpeWcewEp36eBNe5QpsudwzfDb" +
        "phHdnsfQhpVJdgLfaopI5daEfhuo8adWEfmwovxdTofpaojCdSufqloWRdSzfqyoJhdTJfqZn84dTXfqInwadTEfqVnkKdSWfq4nYMdRcfronMldQifsXnBYdP1fs6m2qdPbftMmsddPDftGmi0dOxfs4mZ0dOhfsqmRfdN-fsTmJ3dMbfrG" +
        "mDAdK7fqGl87dJgfpTl3qdINfoslzQdDpfkhlvuc_2fgpltEc9jfdOlrUc3dfT-lqecxBfIA",
        "TJ6bigUwsTK_baeUs4TNPbSDUmRTQqbJZUfhTVNbAYUbCTa4a16UaGThoapUUdMTpcab9UkVTyRaO8Uu6T8EaCAU60UGyZ3mVI7USXZ2LVgHUewZ9YWB2Ur4aRcW0qU5rapOXw2VIEa7gYuTVW_bEsZnrVmYbEdaZDV2Ia7Va_XWGLampbUI" +
        "WWbaR_bgpWmzaDQbrIW3OZ4-bzCXHnZyPb4ZXX3ZuYb7gXn6Zssb8uX3qZskb8pYHCZtQb70YV-ZuGb64YkXZuab6cYyKZt7b6wY_SZs6b7kZLrZryb8pZXQZq-b9xZh-Zqlb-dZrwZq4b-7Z0lZsgcAUZ8ZZt9cBhaDKZvBcCwaI1ZxdcGR" +
        "aNYZ1lcLraQyZ5HcPUaTDaEOcYuaUIamhc3TTJ6bodU3CTK_btZVBDTNPb3ZVOETQqcC6Vc0TVNcOIVt5Ta4cWvWBSThoccmWYETpcchjWytTyRcmeXQaT8EcsYXwZUGyc0JYR4USXc9BY0CUewdFgZXIUr4dKRZ5qU5rdJBabKVIEdB5a9i" +
        "VW_cz0beHVmYcggb7JV2IcL-cVUWGLb6UctUWWbbtqdCWWmzbjgdRuW3Obbcdb-XHnbV-disXX3bSndmVXn6bRVdn-X3qbRSdn-YHCbSDdnPYV-bS7dmWYkXbTRdl7YyKbS0dmSY_SbR1dnIZLrbQndoHZXQbPVdovZh-bOido_ZrwbOMdoy" +
        "Z0lbM0dm_Z8ZbLpdlXaDKbKadkKaI1bHvdiNaNYbCdddmaQya-8dZvaTDa6tdSyaUIayIdDr",
        "s2EbigUwss0_baeUs4syvbSDUmRsvVbJZUfhsqxbAYUbCslHa16UaGseWapUUdMsWiab9UkVsNtaO8Uu6sD6aCAU60r5MZ3mVI7rtnZ2LVgHrhPZ9YWB2rUHaRcW0qrGUapOXw2q36a7gYuTqo_bEsZnrqZnbEdaZDqJ2a7Va_Xp50ampbUI" +
        "ppjaR_bgppZLaDQbrIpIwZ4-bzCo4YZyPb4ZooHZuYb7goYEZssb8uoIUZskb8pn48ZtQb70nqBZuGb64nbnZuab6cnN0Zt7b6wnAsZs6b7km0UZryb8pmovZq-b9xmeBZqlb-dmUOZq4b-7mLZZsgcAUmDlZt9cBhl80ZvBcCwl3JZxdcGR" +
        "lymZ1lcLrlvMZ5HcPUls8aEOcYulr3amhc3Ts2EbodU3Cs0_btZVBDsyvb3ZVOEsvVcC6Vc0sqxcOIVt5slHcWvWBSseWccmWYEsWichjWytsNtcmeXQasD6csYXwZr5Mc0JYR4rtnc9BY0CrhPdFgZXIrUHdKRZ5qrGUdJBabKq36dB5a9i" +
        "qo_cz0beHqZncggb7JqJ2cL-cVUp50b6UctUppjbtqdCWpZLbjgdRupIwbbcdb-o4YbV-disooHbSndmVoYEbRVdn-oIUbRSdn-n48bSDdnPnqBbS7dmWnbnbTRdl7nN0bS0dmSnAsbR1dnIm0UbQndoHmovbPVdovmeBbOido_mUObOMdoy" +
        "mLZbM0dm_mDlbLpdlXl80bKadkKl3JbHvdiNlymbCdddmlvMa-8dZvls8a6tdSylr3ayIdDr"]
    /// Seams, rims, letters and symbols. Split by a dot; the first letter says how to tell if it is hidden.
    static let lines = [
        "n1CjhNEwqBvj12ZgyBvzCvh2IygoAvefwh2UughNvQXwh2gZgaRvBpxh2rzgTGuyIyg227gLruhqyg3BzgD-uQLzg3Rmf39t0Y0f3gvfrgtXQ0f3vFfeos5l0e38dfRTscM0e4Kte_wr6rzd4U8exOrhBzd4d4ehurI3zc4jCeWvq5oyc4nh",
        "eLJqrEyb4rPd-2qdJyb4uKdx2qPwxa4wTdkOqCzxa4xmdV-p2LwZ4yEdHNppzwZ4xsc3-pdnvY4wccoWpRjvY4uUcYapFivX4rUcIQo5juX4lLbv1onmtW4gAbfkobmtV4Z-bPaoPisV4TGa_goDWsU4Lcav6n3ArT4DDagtnqdrT384aZqn",
        "ndrS3vWaD2nTLqS3guZu8m_apR3RKZbLmr0pR3A1ZIamYpoQ2v5Y21mFioP2YoYhHlsGnP2GvYRrlZLnO10fYDNlF-mN1blXwjksSmN1IeXjVkYrlM0n2XOsj3gkM0TzXDTjjZkLzxqWxBjB0kLzVxWjkim7jKyyTWT-iFQiKyVjWIjhqUiJ",
        "xp9V4whBtiIxFZVsrgfkhIwZiVfof2XhHvuCVT3fM4hHu8NVHaecHhGuSoU9ydyChGtw2U2ZdOShFtP4UvecpVhFsvtUpScC1hEsQWUj1baNiErxzUfZavIiDrfzUdsaUbiCrT9UdOaCijCrCXUeAZoEkCq2wUf3ZXJlBqw_UhSZPCmBqlhU",
        "lTY_yYAqf0Un9Y4wWBqaIUrFYyOUBqUeUuvYsPTC.nK9chNEwqBQjKJlgyBvzCQhJ3NgoAvefPhJrRghNvQXPhJfmgaRvBpOhJUMgTGuyINgJJDgLruhqNgI-LgD-uQLMgIuZf39t0YLfIfPfrgtXQLfIQ5feos5lLeIDhfRTscMLeH1Re_w",
        "r6rMdHrCexOrhBMdHiHehurI3McHc8eWvq5oNcHYeeLJqrENbHUwd-2qdJNbHR0dx2qPwOaHPsdkOqCzOaHOYdV-p2LPZHN6dHNppzPZHOSc3-pdnQYHPicoWpRjQYHRqcYapFiQXHUqcIQo5jRXHazbv1onmSWHf-bfkobmSVHmAbPaoPiT",
        "VHs5a_goDWTUH0jav6n3AUTH88agtnqdUTIDGaZqnndUSIQoaD2nTLVSIfQZu8m_aWRIu0ZbLmr0WRI_KZIamYpXQJQFY21mFiXPJnWYhHlsGYPJ5PYRrlZLYOKLfYDNlF-ZNKkaXwjksSZNK3gXjVkYraMLYJXOsj3gbMLsLXDTjjZbLMOU",
        "WxBjB0bLMqNWjkim7cKNNrWT-iFQdKNqcWIjhqUdJOWBV4whBtdIO6lVsrgfkeIPmcVfof2XeHQR9VT3fM4eHRDyVHaecHeGRtWU9ydyCeGSPIU2ZdOSeFSwHUvecpVeFTQSUpScC1eETvoUj1baNdEUOMUfZavIdDUgLUdsaUbdCUsCUdOa",
        "CicCU9nUeAZoEbCVJOUf3ZXJaBVO_UhSZPCZBVaeUlTY_ynAVgLUn9Y4wpBVl2UrFYyOrBVrhUuvYsPsC.n1CjisyvvFro1YMiiqvf_so1mHibzvVfsn16RiRSvE5tn2HOiKEu5Gum2Z-h-2umCvm2mBh3EuYPvl2xvhvCuJdwl29Hhmut5o",
        "xl3IKheOto5xk3YIhRTtOkyk3nchEdszUyk32Gg34sXqzj4DxgsAr8zzj4VJgc8rZP0j4lqgOvq180i41fgBUqS20i5Eyf0mpv51i5TpfoepM21h5stfUZoOq2g56efJanqb2g6H3e-xnFq3g6hfeqdl643f6tuegzlVC3f68geVLklb3f7V",
        "3eBfjO-3f7txdvNh3h4f76bdl0hGd4f8EKde1gfC4f8NjdYdf3g5f8WjdSwfP85f8fLdN4eob5f8lYdKyeK56g8rVdIQdtf5g8y2dFwdGl5g852dEHcgG5h9AUdDKb6I5h9I7dCobCW5i9QNdCraMM5i9XPdCsZPI6i9c8dB4YUJ6j9g4dAM",
        "Xik6j9jmc97W5L6j9lvc6vWPN6j9nTc2gVj77k9n7cyRVAQ7k9n9ctMUbQ7k9nXcnST0m7l9l4cgpTMa7l9kAcbRStU7m9hXcVlSNe7m9dzcPoRtC7n9ZGcJdRMJ7o9THcDIQrA8o9OUb-2QU48p9Fwb4ZPzy8p8_Db0GPd89p83ebv0PIZ9",
        "q8vAbrjOzZ-q8lkbnUOfP-r8bIbjHOMO_r8Pube8N6m-S8Jpbc3NyX-R780bYuNjG9Q7vIbUlNVe8O7n_bShNPT8N7ZKbOYNEO7M7JsbKMM6y7K7BvbIFM2q7K6xdbD0Mvn6I6pJbBpMsq6I6YPa9OMn16G6Pra6-Ml-5F5-Ua2XMjS5E5sv",
        "axlMh95D5j4avHMhz4C5SFaqDMic4A43NaiEMlqHC4cOaZsMrZGE4BRaQ8MzZGF3mTaH4M9dGG3LyZ-cNJQFH26RZ4BNSEFI2o4ZxgNblFI2XsZq6NlxFJ1-VZg4N2NFK1twZaHOB1FK1VfZP4OUCFK1FvZI_OgjFL0uzY-kOz0FL0YqY0HP",
        "HuFM0DNYppPcSFMzaCYUrQGhFMyynX_yQxzGMySoXuuRWmGMxmXXXpSKZHMxGpXHySu6HLwmoW4gTTCILwGIWpuT2mIKvrrWeFUSRJKvJ6WPvUz9KJunMWB7VVPLIuDZV0xV2SLHtl5VqsWQdMHs__VelWwtNGsg1VVKXJ0NGsA9VL5XiNOF",
        "rYGVAlX_xPEq2oU3oYWcRDqUeUuvYsPTC.nK9cisyvvFUoKnyiiqvf_ToKZ3ibzvVfTnKFtiRSvE5SnJ4wiKEu5GRmJmAh-2umCQmJZ9h3EuYPQlJOQhvCuJdPlJC4hmut5oOlI31heOto5OkIn2hRTtOkNkIYjhEdszUNkIJ4g34sXqMjH8",
        "NgsAr8zMjHq2gc8rZPLjHaVgOvq18LiHKggBUqS2LiG7Mf0mpv5KiGsVfoepM2KhGTSfUZoOqJgGFgfJanqbJgF4He-xnFqIgFefeqdl64IfFSQegzlVCIfFDeeVLklbIfEqIeBfjO-IfESOdvNh3hHfEFkdl0hGdHfD70de1gfCHfDycdYd",
        "f3gGfDpbdSwfP8GfDgzdN4eobGfDamdKyeK5FgDUqdIQdtfGgDNIdFwdGlGgDGIdEHcgGGhC_qdDKb6IGhC3DdCobCWGiCvxdCraMMGiCowdCsZPIFiCjDdB4YUJFjCfGdAMXikFjCcYc97W5LFjCaQc6vWPNFjCYrc2gVj7EkCYDcyRVAQE",
        "kCYBctMUbQEkCYncnST0mElCaHcgpTMaElCb-cbRStUEmCencVlSNeEmCiMcPoRtCEnCm4cJdRMJEoCs3cDIQrADoCxrb-2QU4DpC6Pb4ZPzyDpDA8b0GPd8CpDIgbv0PIZCqDQ_brjOzZBqDabbnUOfPBrDk2bjHOMOArDwRbe8N6mBSD2V",
        "bc3NyXBREDLbYuNjGCQEQ3bUlNVeDOEYAbShNPTDNEm1bOYNEOEME2TbKMM6yEKE-QbIFM2qEKFOibD0MvnFIFW2bBpMsqFIFnva9OMn1FGFwUa6-Ml-GFGBqa2XMjSGEGTPaxlMh9GDGcGavHMhzHCGt6aqDMicHAHIyaiEMlq4CHjwaZsM",
        "rZ5EH-uaQ8MzZ5FIZsaH4M9d5GI0MZ-cNJQ6HJFuZ4BNSE6IJXGZxgNbl6IJoSZq6Nlx6JKBpZg4N2N6KKSOZaHOB16KKqgZP4OUC6KK6QZI_Ogj6LLRLY-kOz06LLnUY0HPHu6ML8yYppPcS6MMl9YUrQGh6MNNXX_yQxz5MNtXXuuRWm5M",
        "OZnXXpSKZ4MO5VXHySu64LPZXW4gTTC3LP52WpuT2m3KQUTWeFUSR2KQ2FWPvUz91JRYyWB7VVP0IR8mV0xV2S0HSaFVqsWQdzHS__VelWwtyGTfJVVKXJ0yGT_CVL5XiNxFUn4VAlX_xwEVJWU3oYWcuDVrhUuvYsPsC.nVrhUuvYsPsCWO",
        "2UtfY0UtCWyNUrzY7ntBXVlUprZB-tBXtLUoBZFmsAYdTUkXZLuTAZQEUg4ZRKUAZ2LUe5ZVJqAapCUdKZaepAcB8UcbZjspBc0wUcvZoTpBda4UdEZrMpBeNpUdlZuQpBezwUd-Zv8pBfZ3UeQZxBpAf__UeXZxZpAgmHUeQZxBWAhMOUd-",
        "Zv8WBhyVUdlZuQWBilHUdEZrMWBjLPUcvZoTWBj-CUcbZjsWBlW8UdKZaeWAmJzUe5ZVJVAmv7Ug4ZRKrAnirUkXZLusAoVhUoOZFNSAou8Up_ZBOSBpVCUsMY6MSCpuaUtYY06SCqUeUuvYsPTC.nqUeUuvYsPTCqVyU1PYiNQDqXAU8WYZ",
        "xOEqYHVEAYS4LFqZIVMKYNdJGqaEVUxYJeGHqa6VdvYG1EIqbqVnCYFfBKqcWVwmYFWC1qc8V6XYGWD2qdeWEQYIWF2qd8WOLYLOG2qeVWYFYO2H2qe8WrnYX8I2qfLW1KYdQJ2qfdXHvYpBJ2qfhXQwYvYK2qfhXiNY82K3qfLX6-ZSbL3q",
        "exYKiZhXL3qeOYZVZwdM3qcmY7naWSM3qbiZVfa01N3qbKZvdbUcN3qbqaDnbtFN2qdHaYicGQN2qfxauWcfnN2qiVa9UcwQM1qlmbMidALM1qpkbbvdOwM1quPbqudbNL0qw1byFdgdLzq2jcAodpCKzq87cPEdvOJyrAYcWVdxnJyrHxcl",
        "Jd1mJyrccdMPd-jJyrptdk1eE3Jyr7eeGQeObJysISefdeWZJysUMe4jefxKysbYfJHenMKysh1fZdevzKysnbfpee5uKysp2fxVe_OKysuBgAyfLMKxsxWgP5fYQKxsz8getfmLKxs16gtNf06Kys35hCagMTKys60hx1hF1Lys9UiGMhdR",
        "LztADiUMhruLztB1ibUhykLztGYipuh_gLztMPi4PiLgMztTYjG4iWiM0tbvjVrigqM0tlSjkkip6M0tv-jzeiybN1t7ykCTi6SN1uPUkYKjFMN2udVkmVjMEN2uzZk62jWHO3vR6lUpjjoO4vhSlg0jqsP4v4RlyQj1vP5wd1mNckJPP6wz",
        "nmc3kVlQ7xBsmmukeGQ7xcmm5ykwGQ8xvdnIKk-vQ9x7VnSDlJMQ9yGkncSlUUQ-yWInsLlmQR-yj_n8el5nu-yv_oM-mOQv9y58odrmkCv8zBvouqm61w7zHgo_7nShw6zKSpLnniyw5zMRpXhnzbx5zNhpjnoEbx4zOFpvooVrx4zNxqBF",
        "owCx3zMTqRSpLAw2zK0qbCpdTw1zIBqnrp5Tv0zF5quhqMUv0zDmqz5qfiuzzBMq3qqy4tyy-sq6BrGctyy4Tq9-r61ty.nVrhUuvYsPsCVqMU1PYiNvDVo_U8WYZxxEVn3VEAYS40FVm2VMKYNd2GVl7VUxYJe5HVlFVdvYG17IVkUVnCYF",
        "f-KVjpVwmYFW91VjCV6XYGW82VigWEQYIW62ViDWOLYLO52VhpWYFYO242VhCWrnYX832Vg0W1KYdQ22VgiXHvYpB22VgdXQwYvY12VgeXiNY8213VgzX6-ZSb03VhNYKiZhX03VhxYZVZwdz3VjYY7naWSz3VkdZVfa01y3Vk0ZvdbUcy3V",
        "kUaDnbtFy2Vi3aYicGQy2VgOauWcfny2Vdqa9UcwQz1VaZbMidALz1VWabbvdOwz1VRvbqudbN00VPJbyFdgd0zVJccAodpC1zVDDcPEdvO2yU_mcWVdxn2yU4OclJd1m2yUjjdMPd-j2yUWSdk1eE32yUEgeGQeOb2yT3sefdeWZ2yTrze4",
        "jefx1yTkmfJHenM1yTeJfZdevz1yTYkfpee5u1yTWIfxVe_O1yTR-gAyfLM1xTOpgP5fYQ1xTMDgetfmL1xTKFgtNf061yTIFhCagMT1yTFKhx1hF10yTCriGMhdR0zS_8iUMhru0zS-KibUhyk0zS5mipuh_g0zSzvi4PiLgzzSsnjG4iWi",
        "z0SkQjVrigqz0Satjkkip6z0SQAjzeiyby1SENkCTi6Sy1RwqkYKjFMy2RiqkmVjMEy2RMmk62jWHx3QuElUpjjox4Qeslg0jqsw4QHulyQj1vw5PiJmNckJPw6PMXmc3kVlv7O-SmmukeGv7OjZm5ykwGv8OQhnIKk-vv9OEqnSDlJMv9N5",
        "bncSlUUv-Np3nsLlmQu-Nb_n8el5nR-NP_oM-mOQQ9NGCodrmkCQ8M-Pouqm61P7M4fo_7nShP6M1tpLnniyP5MztpXhnzbO5MydpjnoEbO4Mx5pvooVrO4MyOqBFowCO3MzrqRSpLAP2M1KqbCpdTP1M39qnrp5TQ0M6GquhqMUQ0M8Yqz5",
        "qfiRzM-zq3qqy4SyNBTq6BrGcSyNHrq9-r61Sy.nrxIfE1fhGKzr28fHofcHKyr8zfLpfYZKysCffQzfWGKysH2fW-fVcKysMsfeCfWlKysQ6flzfZfKysUfft_fd7KysXXf2WfjrKysZgf-nfqeKysa-gGpfyCKyscdgV8gCQKysdIgqqga",
        "LKysc5g9jgxnKysbshdyhciLysa3hkHhl-LysZFhpohvuKysV8ht6h5zKysRQhwniEBKysLKhxjiN5KysD5hwfiW9Kyr7rhtLieuKyrywhnfik0Kyrpthf6ipBKzrhIhXCirMKzrZohNkirFKzrTwhEJioiKzrPig7GijwLzrMrgyiidSLzr",
        "K4gqeiVyLzrJ0gi6iN5LzrJHgVFh-OKzrI_f0ZhYULzrJlfoFhICLzrLefc8g1_MzrNEfX4gsmMzrPJfTLgjFMzrRxfO6gZkMzrU5fLJgQNLzrYhfH-gHHLzrcofFff-WLzrhNfDzf1_LzrmMfDCfuOLzrrhfDVfnMLzrxIfE1fhGKz.nUO3",
        "fE1fhG1zUJCfHofcH1yUDMfLpfYZ1yT9ffQzfWG1yT4IfW-fVc1yTzTfeCfWl1yTvEflzfZf1yTrgft_fd71yToof2Wfjr1yTmef-nfqe1yTlBgGpfyC1yTjigV8gCQ1yTi2gqqgaL1yTjFg9jgxn1yTkShdyhci0yTlHhkHhl-0yTm5hpoh",
        "vu1yTqCht6h5z1yTuvhwniEB1yT00hxjiN51yT8FhwfiW91yUEUhtLieu1yUNOhnfik01yUWRhf6ipB1zUe3hXCirM1zUmXhNkirF1zUsOhEJioi1zUwcg7Gijw0zUzTgyiidS0zU1HgqeiVy0zU2Kgi6iN50zU24gVFh-O1zU3Af0ZhYU0z",
        "U2afoFhIC0zU0gfc8g1_zzUy7fX4gsmzzUw1fTLgjFzzUuOfO6gZkzzUrGfLJgQN0zUnefH-gHH0zUjWfFff-W0zUexfDzf1_0zUZzfDCfuO0zUUefDVfnM0zUO3fE1fhG1z.nUMzkCCy02gwUq5j7Zy6ngwU_Cj3xy9jhwVTPj0ry_thwVn",
        "ejyCzBDhwV7wjvzzBmhwWQFjt9zBfhwWkcjsfzA4hvXNRjqyy-9hvYAcjqvy8UgvYzujsNy5ygvaF8jvQy2TfwavGjwRy1XfwbYOjwyy1LfwcLjjwky10fwc0hjvky20gwddXjtzy4LgvfDCjoQy7kgvfhejnLy8Igvf_6jmwy8VgvgeWjnL",
        "y8Ifvg8zjoRy7jfviiljt1y4JfvjLejvmy2zfwj0ejwly1ygwkn0jwyy1KgwlQ8jwRy1Xgwl6DjvPy2UgwnMKjsKy51fvn_Wjqry8Xfvoydjquy-_evpbQjsczA5evpvnjt6zBfewqD8jvyzBmewqYQjyCzBCewqsij0ry_sewrAxj3xy9ie",
        "wrU-j7ay6mfwrzMkCCy02fw.nrzMkCCy02fwsCykKqysbevsQykUZyjaevsdRkfPyaBeusoYkrKyQbetsyNk4MyG4dss65lGWx9jcrtChlVkx0fcrtMQluDxnIbqtRwl_JxeCaqtWmmQkxUkZptelm0GxAxYptjanPBwxeXptnjnqCwiNWot",
        "rSoFGwTeVottsoXPwKNVntxUoyxv9dUntz3pFlv12Tmt8sp-_vhERmuAQqRivZsRnuENqjZvRnRnuIpq0XvIpQouLDq8dvDwQpuQXrLmu5JQquTSrSiuzYQruWarY9utUQsuZwre2um7QtudVrkOugSRuulQrtfuSaRwuporxauLQSxuzTr4",
        "Bt8yTzu-Sr9GtuWU1vEUr_ItnQV2vRjsCOtZcX5vYwsDPtSvY6voQsD8tFrb9vwesDms_Uc_wBvsBnszFl9wKtsACstRl8wdLr8Bsifm7wwIr3LsZFn6xDWrxrsRQo5xWlrrksLJo4xgIroUsIxp4xpkrk8sG5p3x8Grd4sEqp2yOCrWOsEQ",
        "q1yfRrNqsFYr0ynnrJBsGds0y3rq_BsJktzzG0q0EsN0uxzU9qn_sS7vwziAqawsYuwuzt3qMisfIwtz4ep9ssmRxs0B1pudsuKxr0GFpmssyWxq0NxpWzs7Cxp0UfpGXtD-xp0aTo1TtM8xo0fWojxtV4xn0jtoR5teuxn0nfn_qtnUxm0s",
        "Rnjxtzexm0wLnHjt-9wl0zYmrQuKJwl04PlyfugAvl07ZlCquxXuk0-vkIXvEZtl1AJjrovObsl1A-jY7vV_sm1BsjGxvewrn1CSi1RvpKro1CjisyvvGro.nUMzkCCy02gwT9MkKqysbhvTvNkUZyjahvTitkfPyaBhuTXmkrKyQbhtTNxk",
        "4MyG4isTFGlGWx9jjrS9elVkx0fjrSzvluDxnIkqSuOl_JxeClqSpYmQkxUkmpSham0GxAxnpScknPBwxeopSYbnqCwiNpoSUsoFGwTeqoSSToXPwKNqnSOqoyxv9drnSMHpFlv12smSDSp-_vhEumR_uqRivZsunR7xqjZvRnunR3Wq0XvI",
        "pvoR07q8dvDwvpRvorLmu5JvqRstrSiuzYvrRplrY9utUvsRmPre2um7vtRiqrkOugSuuRavrtfuSauwRWWrxauLQtxRMsr4Bt8yszRBsr9GtuWr1Q7qr_ItnQq2QucsCOtZco5QnOsDPtSvn6QXvsD8tFrk9QPgsDms_Uj_P-QsBnszFa9P",
        "1SsACstRa8Pi0r8BsifZ7PP2r3LsZFY6O8orxrsRQX5OpZrrksLJX4Of3roUsIxW4OWark8sG5W3OD4rd4sEqW2Nx9rWOsEQV1NgtrNqsFYU0NYXrJBsGdT0NIUq_BsJkSzM5Lq0EsN0RxMrCqn_sS7QwMd_qawsYuPuMSHqMisfIPtMHhp9",
        "ssmROsL-KpudsuKOrL56pmssyWOqLyNpWzs7COpLrgpGXtD-OpLlro1TtM8OoLgoojxtV4OnLcRoR5teuOnLYgn_qtnUOmLTunjxtzeOmLPznHjt-9PlLMmmrQuKJPlLHwlyfugAQlLEllCquxXRkLBQkIXvEZSlK_1jrovObTlK_BjY7vV_",
        "TmK-TjGxvewUnK9si1RvpKUoK9cisyvvGUo.nrzMkCCy02fwr9OkEsyygfvsRZkJZyusfvsv4kO4yqpfvtOhkSdyn2guti-kT0ymTgut3ckUcyk5guuL4kUcyjshtuqZkTkyiThuvStkROyhMhtvwikOiyf1itwEMkMHyeAjswXpkJFybEkr",
        "whTkHUyZFlrw0ckDTyUGmqxHWj-tyNznpxjPj28yCGopx1fjxTx47ppyQVjoZxpiqpyzDjcYxTOqpztGjIqwrzqp0cdi5PwK3qp1CiisyvvGro.nUMzkCCy02gwUCwkEsyyggvTulkJZyusgvTQGkO4yqpgvSxekSdyn2fuSdAkT0ymTfuSI",
        "ikUcyk5fuR0HkUcyjsetRVlkTkyiTeuQtSkROyhMetQPdkOiyf1dtP7zkMHyeAcsPoVkJFybEbrPerkHUyZFarPLikDTyUGZqO4oj-tyNzYpOcwj28yCGXpOKfjxTx47WpNvqjoZxpiVpNM7jcYxTOVpMS5jIqwrzVpLjhi5PwK3VpK9cisy",
        "vvGUo.n1CjisyvvGro1IWiYvv4yro1KoiO4v9-so1MMiFJwDbsn1Myh7lwJStn1L7hv1wRXtm1JmhkRwZ2ul1GUhYvwiRuk1CjhNEwqBvj.nK9cisyvvGUoK3piYvv4yUoK1WiO4v9-ToKzyiFJwDbTnKzNh7lwJSSnK0Ehv1wRXSmK2YhkR",
        "wZ2RlK5qhYvwiRRkK9chNEwqBQj.nK9chNEwqBQjLIrhAgw4qQhLUwg0QxFZQeLhogoYxQPSdLoXgiqxVKScL2XgXtxeZTbMMsgIpxrSUaMcYf_exzGVZM1Cfy-x9hWXNO7foGyHvXXNp2fe1yTCXXOFofW-yfHXXOiFfQUyq7YWPIufJGy5",
        "oZWPl-fE2zDpZVQNLfAizPlaVQ0me9rzaTbVRSVe8YzhibVRwNe7tzn9cUSEOe7kzrwcUSsde78zyGdTTAqe8Yz0neTTfFe9Sz3peTUR_e_Iz62fSU60fApz74gRVjqfB9z72gRWWsfDUz61gRX8RfFTz4IgRYkpfF8z34gRZM_fGjz4UfRZ",
        "1YfHNz5efRad9fH8z7UfRcOjfKl0ChfRdB-fL60FFfReJ8fNz0HGgRfcGfPU0IGgRgFKfPg0INfRg4efPD0H8fRh2FfNy0HFfRipcfMc0FzgRjnJfK10DHgRlsMfHwz6ygRmUtfHCz5HgRm9FfGZz4IgRnlbfFyz34fRoN1fFIz4SfRppSfD",
        "Uz61fRqcUfB9z72fRrFKfApz74fRrt_e_Jz62gSsg4e9Sz3qhTtJbe8JzzahTtxue7lztgiUuFye7mzp5jUujue8DzjwjUvBge9IzcxkVvo_e_pzSVlVwQQfDlzGulVwtjfHjy9CmVxUUfOWyuunWxw7fUryjJoXyM8fcKyXGoXyoJfk-yLf",
        "oXzCXfvVyBApXzbaf7Wx26pYzrZgENxvgqZ0CMgSvxjBsa0Xegi3xVWtc0kwgubxLLud0xRg6dw_Zvg03PhAlw4vvh1CjhNEwqBvj.noj1ju5y5rfvoj1jcpzLqeuoj1jJbzcJdtoj1i1NzrTdroj1if6z5bcqoj1h9-0NAcpoj1ha20efco",
        "oj1hPJ0jkcnoj1hDb0nxcmoj1g3t0qxckoj1gsA0sUchoj1gfy0sHddoj1gTi0p3dZoj1gHR0lteXoj1f6_0f6eVoj1fut0YufUoj1fib0QYfToj1fWK0HGfSoj1e9pzymfR.nXcKju5y5rgvXcKjcpzLqhuXcKjJbzcJitXcKi1NzrTirXc",
        "Kif6z5bjqXcKh9-0NAjpXcKha20efjoXcKhPJ0jkjnXcKhDb0nxjmXcKg3t0qxjkXcKgsA0sUjhXcKgfy0sHidXcKgTi0p3iZXcKgHR0lthXXcKf6_0f6hVXcKfut0YugUXcKfib0QYgTXcKfWK0HGgSXcKe9pzymgR.py-yXGnnM3y9YXLn",
        "neiy7yXODnnSy5mXQbnv6yzfXU-oAryrLXZMoQkymOXbJoYFya3XetomIyUfXgTosmyGiXjGo4Rx-_XkRo9cx3HXlSpCHxmhXm4pJ8xVCXnzpPpxMCXoBpRpxC8XoFpTGwwkXnrpUQweNXmopTGwVJXl2pRpwMNXk7pPpv62XimpJ8vygXhO",
        "pGSviqXeEo9cvbPXcTo4RvNiXYaosmvBjXUIofSu8RXR3oYFu3fXPhoQkuviXKroArupzXFpnv6un0XDGnnSulnW9_nVuulaW7dnM3um0W2dm7MuoaW0BmyduqmWxpmp1uwtWtGmZEu0mWq8mQ_u9-Wm7mBqvJVWjXlzmvPtWhxltJvWfWgT",
        "lnFvlNWdzlcTvtFWcxlXov9rWbMlPywGVWaplMrwYKWaClIFwhQWZ_lGpwzoWaZlFfxF-WbclGpxPDWcOlIFxgxWePlMrxpWWfelPyxxsWg2lTcyBiWkAlcTyQBWnqlnFyWqWpqltJyipWt8l6dyn7WwNmBqyw9W08mQ_y0qW3ZmZEy30W55",
        "mhWy8YW--mydy-lXEEnEBy-yXGnnM3.ny8yX5Dm-dkKy7YX-DnQHkLy5yYAfnY3kLy3mYC3nhfkLyxfYHanyQkMypLYLooCJkMykOYNloJqkNyY3YRJoXtjNySfYSvoeLjNyLtYUNokPjNyEeYWwopgjNx88YX8ouqjNxs5YZ1o3hiNxkbYb",
        "xo60iNxS7YctpAhhNxJ8Yc7pChhNxA2Yc-pD-hNwueYclpFIgMwcHYbhpD-gMwTDYawpChgMwKKYYlpA3gMv4zYWRo7LgLvoeYQ7o0DgLvgtYPRovXgLvSVYJKolSgLvLuYF7oflgLu_2X_MoS-gMu6nX7soMIgMuxxXyBn-MgMuuHXuVn2f",
        "gMurEXpYnu5fLummXh2neffKukfXaRnNpfIukPXY-nEbfHukpXWdm7lfGulmXVNmyafFunMXSxmpqfFupVXRnmgsgGuvcXNEmP7gHuzVXK6mH2gHu8tXG5l4hhIvIEXDVlqdhJvObXBvlkAhJvVOXARld8hJvj8W9xlTKhJvr0W8wlOfhJv8",
        "aW7LlGphKwFDW6nlDihKwN2W7elAnhKwW1W7Qk-miKwpHW7Uk8SiKwyRW81k7piKw7dW9Rk77iKxEkW_Hk8ciKxNoW_4k95iKxfQXEXlBxiKxn2XFmlE5iKxwIXINlIMiLx_4XN0lQWiLyOQXT8labjLyU3XXKlgIjLybFXZQlmmjLymBXgL",
        "lz8jLyqwXjwl7HjKyvAXmJmC7jKyyqXp1mKpjKy4ZXu3mbakKy6VXyomjskKy8iX3vm1PkKy8yX5Dm-dkK.rv4DWrBmH8gIwxSXVaoUQgIxttWvsmH8gI.rwKtW4ym1fgIxaAW77m1fgI.p3oGamTq213kiasFrH93h8aunrQb3ezaw4rYy3",
        "W_a0nrpC3SVa2Erw33Hpa4Hr_u27Ra49sNV20ha48sTm2taa4osZe2eVa3Fsj62OQa0Zssf2F8aynswC106auQs1j1sSarss3g1jnao5s451SWaims6B1JzafJs5v05HaXrs3g0xCaTss1j0hlaLVswC0aRaG_ssf0MpZ-Esj60GYZ5hse6z",
        "7GZwXsTmz2HZrzsNVztnZixr_uzqHZeWr4bzkuZVyrpCzi1ZRsrhAzgwZJ8rQbzgjZGUrH9zh3Y_qq21zjXY8qquQzoBY3WqdPzu0YzFqMrzy_YxWqEoz3oYv5p800CUYt2pt90OsYtApgW0VdYtBpaF0j9Yt9pOx0rpYu4pJx07tYxkpBL1",
        "ECYzWo9p1MfY1Zo6n1dsY6Ro2L1mWY9Eo0x13oZDXozq2IlZKeo0x2Q2ZOSo2L2gxZWYo6n2oYZaoo9p2vsZe-pBL29UZn5pJx3JcZxBpUN3O4Z1mpaF3T2Z6KpgW3cWaDMpt93i0aL8p803lQaQLqEo3odaYOqU43pNacBqdP3pCajFquQ3",
        "oGamTq21.n3PvbkhqcyrU3LUbshqs_rU3ISbwKq0_rU3FJbybq9WrU29Ub2LrNmrU24rb3orVarU2t_b5qrkSrU2ieb4Try0qU2cKb3Kr5jqT2Ohb0AsFzqT1_ybvqsQQqT14FbtDsUxqT1wobpDsZQqT1ombl5scvpT1g6bhXsgKpT1Ytbd",
        "ssikpT1Q6bYqsk5pT1IsbUhsmNpS1A8bPCsnboS042bKesnmoS0pCbAxsmTnR0hZa7ssk0nR0SzaxGsgOmQ0LfaswscrlQ0E8anOsZGlPz4CaeLsPkkPzyLaZmsKIkOznxaQcr9_jOzjtaKzr30jOzcNaB5rpjjNzWzZ5VraKiNzU7Z1PrSI",
        "iNzUCZwKrKYiMzTFZovq5jiMzT5ZkNqxeiMzU1Zg-qo5iMzWwZc3qgxiMzY0ZaGqYPiMzfbZTEqIVjMzjhZP9qAljMznrZOOp4jjMzsxZLqpxMjMzyUZJYpqFkMz35ZIgpizkMz-UZG0pcSkN0FIZFbpWHkN0L5ZFcpP2lN0TbZEqpKclN0a",
        "1ZFRpFAlN0i8ZFFpAemN0q4ZGSo77mO0zBZHxo35mO1DzZLmoxUnO1L7ZPBouXnP1UjZRlosanP1cyZVgoqjoP1lcZYioptoP1toZc5oo9oP11uZheooyoQ1-JZlHopnoQ2F-ZqDoqjoQ2VCZ0XouEpR2bxZ61owKpR2pNaF1o20pR2u-aMj",
        "o6bpR20XaTUo-fqS25yaZApDeqS2-WafzpIaqS3C5alfpONqS3Jqay9pZ9qT3Mua4fpgyqT3QYbFgpuUqT3R0bKtp14rT3SRbQ5p9KrT3SmbVzqFErU3R7bbpqMmrU3PvbkhqcyrU.r1IVZLzp0DmO01WZ8Tr5omO.r01WZ8Tr5omO1gQaNG",
        "r5omO1mCaPIr5GmO1rwaQtr3imO1xPaRyr0-mO12SaSVrximO16vaSTrtTmO1-caRtrocmO2BRaQlrjGmO2DHaO9rdemO2D7aM4rXwmO2DraKbrSImO2CXaHrrMzmO2ADaEvrH7mO18zaBsrDtmO14uZ-prAQmO1z-Z7uq9tmO1usZ5Aq8Im",
        "O1pEZ2lq7nmO0-KZlyq7nmO.r0-KZlyq7nmO1t1Z4cq7nmO10gZ6zq7AmO17GZ8oq5MmO2BbZ93q2QmO2HQZ-fqyRmO2MZZ-dqtZmO2QqZ9xqnymO2T7Z8eqhomO2WEZ6mqbImO2XAZ4MqUimO2WtZ1XqOCmO2VMZyMqH4mO2ShZuzqCRmO2",
        "OxZrSp9ZmO2KEZnyp5amO2ElZkap2emO1-fZhRp0qmO14AZeep0DmO1IVZLzp0DmO.pugeYp5rV5ufKYvprnWudnYydrv-ubeY1Pr4guVcY6msJDuRmY9LsRBuITZCAsgLt9AZGYsuDt2qZIYs0btowZL7s_9thPZNetFDtRPZQEtNztI0ZR",
        "HtRatALZR-tUfsuXZTItZBscGZTjtbTsS4ZTetblsAhZSwtacr3cZSHtZBrueZRStXCrdEZPHtRarUtZNwtNzrE0ZKltFDq9WZIws_9qvlZEss0bqjhZAHsnSqeMY9qsgLqVFY4fsRBqRVY1ysJDqLhYwNr4gqJeYtWrv-qIBYqdrnWqG7Yk",
        "rrV5qIPYe7rEdqJyYcGq70qL8YZVqzTqR9YT9qivqaMYO7qTEqfHYMkqLoqqZYIMp9wqwvYGMp3Yq3gYEVpxZrGLYBGpmwrWLX-gpeArelX9dpaZrnOX8mpXUr5CX7cpSysLUX7BpQgsUhX7GpQOsduX7XpQgsv-X8dpSys47X9RpUxtKVX_",
        "dpaZtStYAzpeAtimYD_pmwtqDYF0pr2t31YJ4p3YuD4YOdqEhuJNYQ6qLouSUYWFqaxuWFYYyqivuZRYbjqq7ud7YhOq70ufYYkGrEdugeYp5rV5.nufvZSArIpiLufXZWGrQ-iLueZZY9rZsiLuc0ZdArh6iMuaqZg_rqCiMuX7ZjtryaiM",
        "uUnZnlr6MiMuQvZrWsBwiMuMWZt0sJeiMuHbZxasQfiMuB_Z04sXNiMt8GZ3Asd-iMt1vZ6Nsj9iMtn1Z9xsveiMtgSaAhs0LhMtQSaDHs86hMtH4aEKtAhhMs_PaFBtDnhMstaaGLtIIhMsbJaGmtKahMsR8aGhtKthMsIwaFCtK0gLr2ga",
        "D8tIigLrtlaB6tG9gLrkxaA6tEagLrcMZ-gtBvgLrT1Z9Ks-IgLrLwZ6bs6ZgLrD9Z4ws1ygLq8hZ1usxFgLq1bZzwsrigLquxZwcsl9fLqoiZs_sf-fKqivZqpsZOfKqdbZm_sSgfKqYoZjOsLefKqUVZgmsDxfKqQnZcrr8MfKqNcZYsr0",
        "afKqK0ZV4rsCfKqIzZRzrj7fKqGjZJmrTZfKqGTZGsrKpfKqHqY-hq6AfKqJOY6eqxxfKqLZY2fqpqfKqOHYzxqhSfKqRcYv6qZgfKqZuYocqKofKqeqYk3qDmfKqkEYinp8ffKqwVYcDpwJfKq3GYaNpqKfKq-RYXSplBfKrFyYVvpf7fJr",
        "NqYTJpbtgJreOYQ5pT-gJrm3YQCpQ4gJrvuYOJpOwgKr4rYO3pMXgKsByYOkpK8hKsUKYOhpJyhKsdWYQApJrhKsmgYQdpKihKsvkYSUpLjhKs4hYTJpNihLtBTYVXpPrhLtJ6YWipSwhLtSQYZGpV-iLtiGYeupd6iLtpjYgipjAiLt3SYn",
        "CptuiLt9hYqfpztiLuImYxtqAyiLuNbY0QqINiLuVbY8BqXFiLuYmZAAqe4iLubOZC1qnPiLudPZG5qvXiLueqZK_q3miLufgZN4rATiLufvZSArIpiL.rrg7YP1qR2gItGeY-usZ9gI.rrgGY81sZ9gItHUYRvqR2gI.py78bFkvFdy6QbL",
        "UvW4y4ibOGvffy2NbQyvn_yv3bV3v4hynUbadwILyiRbckwPlycubehwWryQRbh8wjzyCJbkswvUx6jblzw0Zxynbmuw5Axh8bn-xAuxZRboUxDzxHaboZxIUw1JbnsxKmwr9bnCxK4wZrblLxJvwQqbj9xIUv_DbhAxDzv2ibfRxAuvmSbb",
        "Ww5AvenbZLw0ZvXSbW2wvUvJzbR3wjzvDsbPOwdbu45bJqwPlu0PbGxwILusjbA3v4hunGa61vn_ulPa3zvffuj_a0yvW4ujQau1vFduk7apFu0DumqamTurcur4ahBualuvVaeiuSau34aZ8uCwu87aX1t7VvIeaUGttfvO7aSdtnHvVzaQ",
        "_thKvkpaOmtWiv0yaM9tNzv9PaMbtKMwOyaL9tElwXyaMAtCnwqCaMutAVwzOaNXtADxFhaPPtBMxOiaQctCnxXbaR1tElxoqaVItKMxw7aXBtNzyAlabPtWiyO3af_thKyVZaiitnHyhJan7t0PymTaqvt7VyvEawkuKdyypazjuSay1qa2",
        "jualy58a8murcy74bCnu8vy78bFkvFd.ny5Abp2u5MkNy3IbyBvJykNy1Zb0yvSakNyy_b4svaflOysob9xvrBlOykFcCXv6rlOye8cFrwBrlOyZfcGawJMlOyNCcJ2wWTlOx-6cMmwh0kOx3acMfwnTkOxvfcNawr7kOxnYcM7wwckNxe6c",
        "Ndw0DkNxWPcNzw3IjNxNecMuw6EjNxEecMrw8DjNw7ecLNw94jMwpIcKGw_BiMwgDcIDw_JiLwN6cF0w83hLwFBcEbw64hKv8acBpw4whKvz5b_7w1shKvjpb7_wt-hKvb9b50wpWhKvUpb3gwkRhKvHJbyhwYxhJvBDbv3wSZhKu2QbqTwE",
        "jhKutebkfv1bhKuqAbgSvt5hKukjbaQvdXiLuizbWBvVRiLuhibTAvMqiLuhAbKpu8DiLuhibHuuzViMukna_sui2iMum7a9AuaWiMutea1guKpiMuxeazJuCsiMu7RasYt0ZiNvAzaqbttSiNvG6anbtm9iNvNXalytgliNvUOakVtaniNv",
        "blah1tVfiNvjLagutQZiNvrGaf0tLyiNvzaad4tIFiNv74adVtEeiNwNaac3s-3iNwWaac7s84iNwfaaeYs7DiNwxwaffs56iNw67agVs6MiNxD8aiks6piNxM-ajxs8EhNxV3alKs-DhNxefan8tALhMxm_aprtDQhMxvKasxtGchMx3Jau",
        "ztKkhMx-uayMtOwhMyF9a1utTchMyM5a4KtY-hMyTWa76teihLyZWa_xtkghLye_bChtrQhMykDbGjtx8iMysobOyuAOiMywGbS-uHxjMyzHbV_uP8jMy3Nbeduf_jNy48bm4uwekNy5Abp2u5MkN.rv4KbMswJYhJwvma6NvFdhJxjVbVXw",
        "JYhJ.rwvma6NvFdhJwxcajYuBihJ.pluEY4zrTWlt5Y5qrYelsjY7ZrinlrXY8PrnmloCY95rxSll4Y-rr19lgsZAMr-0ldrZA5sC-lW1ZCNsKrlTCZCzsOLlKzZD3sUZlGZZEUsXGk9FZFGsbok4OZFZsdbkuMZF2sgFkj5ZGFshaketZGG",
        "shlkZhZGFshakPOZF2sgFkFNZFZsdbkAWZFGsboj3CZEUsXGjynZD3sUZjqYZCzsOLjmmZCNsKrjfwZA5sC-jcuZAMr-0jXiY-rr19jVZY95rxSjSDY8PrnmjQ4Y7ZrinjPhY5qrYejPWY4zrTWjQCY3DrJJjQ4Y2MrEFjTkY0hq6NjVZYzt",
        "q1ajZ_YyJqsPjcuYxZqn4jjDYwBqfxjmmYvYqcCjqYYuyqYijynYtuqSTj3CYtRqPmkAWYsgqLEkFNYsMqJRkPOYrvqGnkZhYrhqFSketYrfqFHkj5YrhqFSkuMYrvqGnk4OYsMqJRk9FYsgqLElGZYtRqPmlKzYtuqSTlTCYuyqYilW1YvY",
        "qcClaYYwBqfxlgsYxZqn4ljcYyJqsPloCYztq1alrXY1Wq_GlsjY2MrEFlt5Y37rOPluEY4zrTW.rj9bY8qrqEgFk__Y8qrqEgF.rj9bY4zrTWgFk__Y4zrTWgF.rj9bY07q8ogFk__Y07q8ogF.pcwoY4zrTWcwdY5qrYecvHY7Zrinct7Y",
        "8PrnmcqmY95rxScocY-rr19cjQZAMr-0cgPZA5sC-cZZZCNsKrcVmZCzsOLcNXZD3sUZcI9ZEUsXGb_pZFGsbob6yZFZsdbbwwZF2sgFbmdZGFshabhRZGGshlbcFZGFshabRyZF2sgFbHxZFZsdbbC6ZFGsboa5mZEUsXGa1LZD3sUZas8Z",
        "CzsOLapKZCNsKraiUZA5sC-afSZAMr-0acjY_dr6eaX9Y95rxSaUnY8PrnmaTcY7ZrinaSFY5qrYeaR6Y4zrTWaSmY3DrJJaTcY2MrEFaWIY0hq6NaX9Yztq1aaaGYy6qwwafSYxZqn4alnYwBqfxapKYvYqcCas8YuyqYia1LYtuqSTa5mY",
        "tRqPmbC6YsgqLEbHxYsMqJRbRyYrvqGnbcFYrhqFSbhRYrfqFHbmdYrhqFSbwwYrvqGnb6yYsMqJRb_pYsgqLEcI9YtRqPmcNXYtuqSTcVmYuyqYicZZYvYqcCcc8YwBqfxcjQYxZqn4cmAYyJqsPcqmYztq1acsbY0hq6NcvHY2MrEFcwdY",
        "37rOPcwoY4zrTW.rbYUY3SrKhgFa__Y3SrKhgFa__Y98rxogFbx6Y98rxogFbx6Y7KrhOgF.rbVwY7KrhOgFcCjY7KrhOgFcCjY0Eq3lgFbVwY0Eq3lgFbVwY7KrhOgF.piFHcGXwXsiE1cMawfbiCjcYYwuwh-DckDw9sh6-cptxE7h3Ycv",
        "MxL_hurc5pxZXhkFdDQxlpheHdHpxrShXxdLyxwkhJ8dTIx5_g63dZLyBugy8dbryE6gqyddzyHogZ9dg6yLogRXdh5yM5f__disyN6fundh5yM5fmBdg6yLofVNddzyHofNDdbryE6fFHdZLyBue2CdTIx5_eoOdLyxwkeh3dHpxrSeb6dD",
        "QxlpeRTc5pxZXeMtc0ixSzeFAcptxE7d_aceQw2Sd9bcYYwuwd7KcMawfbd64cGXwXsd8Ab6TwIRd9bb0WwAod_abudv5GeFAbjBvqdeImbdhvjZeRTbTDvWBeb6bJevJveh3bFFvEGeoObA8u-0e2Ca5lu1ZfFHaziutqfNDaxDuqefVNau",
        "7unwfmBarzujwfunaqzuiff__aqCuhegIsaqOuhugZ9arzujwgqyau7unwgy8axDuqehCja2ZuxThJ8a5lu1ZhRCa9Gu55heHbFFvEGhpmbOJvPvhurbTDvWBh3YbdhvjZh6-bjBvqdh-DborvxsiCjb0WwAoiD-b6TwIRiFHcGXwXs.re5O",
        "bOQvP7gOe_EbK8vLtgOfFPbH7vH1gOfLubFNvEWgOfSgbCzvBQgOfZibAuu-ngOfg0a_Au8ZgOfoVa9ou6pgOfwDa8ou5YgOf38a8Bu4lgOf__a70u4UgOgIDa8Bu4lgOgP9a8ou5YgOgXqa9ou6pgOgfLa_Au8ZgOgmdbAuu-ngOgtgbCzv",
        "BQgOg0RbFNvEWgOg6xbH7vH1gOhA8bK8vLtgOhGybOQvP7gOhJxbSrvVmgOhI-bYlvdJgOhE_bfpvmLgOg-ZbnhvwRgOg1vbv4v6-gOgrob4YwF4gOggocAtwQhgOgVTcIgwaggOgKPcPewjZgOf__cVOwqxgOf1wcPewjZgOfqscIgwaggO",
        "ffXcAtwQhgOfUXb4YwF4gOfKQbv4v6-gOfBnbnhvwRgOe7BbfpvmLgOe3CbYlvdJgOe2PbSrvVmgOe5ObOQvP7gO.rgdOcnyxCjgOgkhchfw6hgOgsscZ7ww0gOg1PcRYwl4gOg9scIQwaLgOhFkb-1wOHgOhMZb1dwCIgOhRsbshv2rgOhU",
        "_bkVvsMgOhVzbdOvjFgOhTqbXjvb0gOhX9bbevg3gOhb3bfnvmKgOhfYbj8vrsgOhifbobvxcgOhlLbtGv3agOhnabx6v9kgOhpLb22wD5gOhqdb76wKYgOhrPcBGwRBgOhrgcGYwXygOhrJcMjwfqgOhqFcSkwnYgOhoVcYbwu5gOhl8ceH",
        "w2MgOhi7cjnw9NgOhfUco5xD-gOhbJct7xKagOhWccyuxQjgOhROc3OxWTgOhLhc7bxbsgOhLhc7bxbtgOhLfc7bxbtgOhLdc7cxbvgOhLac7fxbwgOhLVc7gxbzgOhLQc7ixb2gOhLKc7kxb4gOhLDc7nxb8gOhK7c7pxb-gOhKyc7rxcBg",
        "OhKnc7uxcFgOhKbc7xxcIgOhKOc7zxcLgOhJ_c71xcPgOhJwc73xcRgOhJfc76xcTgOhJOc77xcWgOhI7c78xcXgOhInc79xcYgOhIRc79xcYgOhGdc73xcRgOhEMc7ixb2gOhBac66xbCgOg-Gc55xZvgOg6Oc4bxX3gOg1wc2cxVUgOgwq",
        "cz3xSAgOgq4cwmxN1gOgkacsnxItgOgdOcnyxCjgO.re1Nc7rxcBgOe1Ec7pxb_gOe08c7nxb8gOe01c7kxb4gOe0uc7ixb2gOe0pc7gxb0gOe0lc7fxbygOe0hc7exbvgOe0fc7cxbugOe0dc7bxbtgOe0cc7bxbsgOeuwc3OxWTgOepicy",
        "uxQjgOek1ct7xKagOegqco5xD-gOedDcjnw9NgOeaCceHw2MgOeXpcYbwu5gOeV6cSkwnYgOeU1cMjwfqgOeUecGYwXygOeUvcBGwRBgOeVhb77wKZgOeWzb22wD7gOeYlbx7v9lgOeazbtHv3cgOedfbocvxegOegmbj9vrtgOekHbfovmL",
        "gOeoCbbfvg4gOesUbXjvb1gOeqMbdPvjHgOerAbkWvsOgOeuUbsjv2tgOeznb1fwCLgOe6cb-2wOJgOfCUcIRwaMgOfKxcRawl5gOfTUcZ8ww1gOfbechhw6hgOfiycnzxCkgOfblcsnxIugOfVHcwmxN2gOfPWcz3xSAgOfKPc2cxVUgOfF",
        "xc4cxX3gOfB5c55xZvgOe-lc66xbCgOe70c7ixb2gOe5ic73xcRgOe3uc79xcYgOe3Yc79xcYgOe3Ec78xcXgOe2xc77xcWgOe2fc76xcTgOe2Oc73xcRgOe1_c71xcPgOe1wc7zxcLgOe1kc7xxcIgOe1Yc7txcFgOe1Nc7rxcAgOe1Nc7r",
        "xcBgO.rf__c66xbCgOf_Pc7NxbbgOf9Fc8CxcdgOf5vc9OxeBgOf1Yc-txf5gOfwOdAVxh-gOfqcdB9xkDgOfkPdDexmAgOfdzdExxnqgOfXUdFsxo2gOfQ_dGHxpZgOfOqdGHxpZgOfMidGBxpQgOfKmdF0xpAgOfI4dFjxoqgOfHYdFQxo",
        "SgOfGGdE8xn4gOfFDdEoxnfgOfEPdEXxnIgOfDrdEJxm3gOfDYdEBxmsgOfJLdGjxp9gOfPCdIzxs0gOfU-dKxxvVgOfa9dMcxxfgOfhAdN2xzSgOfnGdO_x0vgOftOdP4x13gOfzadQfx2qgOf5ndQ3x3JgOf_2dQ_x3TgOf__dQ_x3TgOg",
        "GQdQ3x3JgOgMedQfx2qgOgSpdP4x13gOgYydO_x0vgOge4dN2xzSgOgk8dMcxxfgOgq8dKxxvVgOgw4dIzxs0gOg2xdGjxp9gOg8ndEBxmsgOg8TdEJxm3gOg7vdEXxnJgOg68dEpxnfgOg55dE8xn4gOg4ndFQxoSgOg3HdFjxoqgOg1ZdF",
        "0xpAgOgzedGBxpQgOgxVdGHxpZgOgvAdGHxpZgOgordFsxo2gOgiMdExxnqgOgbwdDfxmBgOgVjdB9xkEgOgPxdAWxh_gOgKmc-vxf7gOgGQc9QxeDgOgC5c8ExchgOgAwc7PxbdgOf__c68xbGgOf__c66xbCgO.ngmZXdBnhBgJgq7XdIn",
        "hTgJgvXXdeniKgJgzpXeBnjkgJg3rXeznlggJg7ZXfxnn8gJg-tXg6nqzgJhBlXiOnuEgJhD8XjrnxqgJhFwXlPn1hgJhG-Xm4n5kgJhHmXoln9vgJhHmXqToB8gJhG-XsBoGGgJhFwXtsoKJgJhD8XvSoN_gJhBlXwxoRlgJg-tXyIoU1gJ",
        "g7ZXzVoXsgJg3rX0WoaHgJgzpX1JocCgJgvXX1vodcgJgq7X2GoeTgJgmZX2NoelgJfVEX2GoeTfJfQnX1vodcfJfMVX1JocCfJfITX0WoaHfJfElXzVoXsfJfBRXyIoU1fJe-aXwxoRlfJe8DXvSoN_fJe6PXtsoKJfJe5AXsBoGGfJe4ZX",
        "qToB8fJe4ZXoln9vfJe5AXm4n5kfJe6PXlPn1hfJe8DXjrnxqfJe-aXiOnuEfJfBRXg6nqzfJfElXfxnn8fJfITXeznlgfJfMVXeBnjkfJfQnXdeniKfJfVEXdInhTfJfZmXdBnhBfJgmZXdBnhBgJ.narhhfb0TbfpasAhZa0WQfpatXhTf",
        "0Y8fpavkhNw0bcfoaykhIT0dsfoa2VhDP0fqfoa6yg-p0hVfna_3g6n0itfmbFdg3O0jzfmbLfg0h0kpfmbR2gyl0lPflbYbgxc0lpflbfHgxG0l2flblygxm0l2flbsWgy50lpfmbyrg0-0lMfmb4qg3z0kefmb-Mg7T0jdfncDMg_c0iGf",
        "ocHkhEG0gagocLQhJO0eYgpcOKhOt0cDgpcQRhUe0ZdgpcRhhaZ0WpgqcR6hgY0TqgqcRbhmV0QmgqcQEhsK0NigqcN3hxx0KhgrcK2h3E0HrgrcHFh790FBgrcCoiAY0Cpgrb9kiEQ0Algrb3-iHhz-2grbx8iKGz9fgqbrliL9z8hgqblA",
        "iNFz78gqbeUiNaz7xfrbXoiM-z8AfrbRFiLxz8ofrbKwiJ0z9qfrbExiHJz_Efra_OiDz0A0fra6Oh_20C6fra12h7W0FSfqayLh2X0H5fqavQhw_0KrfqatKhrU0Nkfqar5hlb0Qgfqarhhfb0Tbfp.nfQoiDbz_vgrfKEiCp0AMgrfG8iB",
        "q0AvgrfBSh-q0Cbgre8xh6b0Eygre7Ch380GKgre40hyf0JMfre4Xhss0MXfre40hpz0N6fqe7ChkT0Q0fqe8xhhy0SHfqfBShdg0USfqfD_hbz0VIfqfKEhZd0WRfqfQohYq0WqfqgyqhY30Wkgqg5Chac0Vygqg7_hbz0VIgqhBIhfh0TR",
        "gqhE8hkT0Q0gqhHKhpz0N6gqhHnhss0MXgrhHKhyf0JMgrhE8h380GKfrhDOh6b0Eyfrg-sh-q0Cbfrg7_iAV0Bffrg16iCp0AMfrgvWiDbz_vfrfQoiDbz_vgr.nj3CVosY23G-j85VngY2SG-j_sVmOY12G-kExVibY0zF-kG7VgBY0SE-",
        "kKWVagYzaD-kMVVUgYzCA-kMvVRgYzFBBkMVVLwYzrEBkLiVJIY0MFBkIzVEjY1iHBkG7VCpY2RIBkCVU_tY3tJBj_sU-tY4VKBj5_U9pY5OKBjQBU_FY7xKChbAVEDZDjJBgnAVFbZFuJBf__VFxZGR2AfY_VFbZFu2Bek-VEDZDj2BcI9U",
        "9lY5d1BcDFU-BY421BcASU-tY4V1Bb7OVBCY3B2Bb5DVCpY2R3Bb1oVGuY015Bb0dVJIY0M6BbzPVOkYzT8BbzPVRgYzF-Bb0dVXiYzJ--b3LVdXYzz8-b5DVgBY0S7-b9pVkhY1W6-cASVmOY125-cF_VoVY2o5-cv9VqQY5e59eK-VudZA",
        "o5-e-_VwSZDx5-fl_VxEZFG5_f__VxPZFY5_g0AVwnZEVG-hoAVu_ZBiG-jQBVqQY5eG9j3CVosY23G-.nY7DVjlYwd6-Y78VpYYxv5-Y9jVvRYzd4-Y_3V1IY1g3-ZC1V6yY3z2-ZGZWAIY6P1-ZKhWFAY8r1-ZPIWJRY-_0-ZUIWMzZBC0",
        "-ZZcWPhZCs0-Ze-WRUZD40-ZkoWSJZEi0-ZqUWR_ZEm0-Zv8WQ2ZEF0_Z1aWOwZDB0_Z6nWLxZBf0_Z_dWH-Y_k0_aD5WDfY9Y1_aH0V-bY7D1_aLKV47Y4u2_aN5VzIY2g3_aP8VtLY0g4_aRRVnOYy15_aR4VhYYxi6_aRvVbxYwr8_aQ2",
        "VWfYwO-_aPPVRoYwM-AaM7VNNYwe8AaJ9VJSYxB6AaGYVF3Yxu5AaCRVC9Yyh3AZ9qVAlYzT2AZzWU9WY0k1AZt0U8fY081AZieU8RY1A1AZXYU-CY0J1AZSLU_qYzb2AZNVVBxYym3AZI5VEZYxt4AZE-VHhYw25AZBoVLIYwF6AY-5VPNY",
        "vf8AY82VTvYvL-BY7hVYsYvM--Y66Vd_Yvn8-Y7DVjlYwd6-.nUPXZamr3GfKUOzZh_sGWfLUNKZpWsVhfLUKcZwrskjfLUGoZ37szZfLUBxaAVtBlfLT73aHZtPzfLT09aPktdQfLTtEaWYtqneLTkNadBt3deLTadajeuDteLTP1apvuPV",
        "eLTEYavzuaQeLS4Ja1nukceLSrNa7Mut2eLSdlbBwu2CeMSPXbGzu9vdMSAlbLlvEhdLRxUbO2vKwdLRhpbTCvPodLRRnbW6vThdLRBTbZQvWydKQwxbcgvYoeKQgGbeOvZ1eKQPXbfmvZ-eKP-nbgqvZEeJPt8bhavXIeJPdabh1vUJeJPN",
        "Gbh7vQIeJO9EbgfvLeeJOtZbf-vFdeKOeIbfKu-edKOPXbeEu2jdKOBIbbduuGdKNzhbZzukZdLNmkbWruaPdLNaVbUhuO7dMNO5bQ6uDPdMNEQbL4t3PcMM6gbH3tqPcNMxqbCctdBcNMpwa7otPqcOMi2a16tBdcOMc8au2szOcOMYFamc",
        "slCcOMUSafMsWNbOMRjaWpsHjbOMP6aODr4wbOMPXaGrrpgbOMP6Z-ErapcNMRjZ1erL2cNMUSZuKq8zcNMYFZlrquWcNMc8ZegqfycMMi2ZXbqRjcMMpwZQfqDudMMxqZIdp2vdMM6gZB0pp6dMNEQY7WpdpdMNO5Yz3pSadMNaVYslpH3d",
        "NNmkYlio-DcNNzhYdgo1acNOBIYW9otNcNOPXYQrol5dNOeIYL6ofGdMOtZYHaoZQeMO9EYDOoUXeLPNGX_WoQeeLPdaX9AoNOfLPt8X6-oK_fLP-nX6foJbfLQPXX6VoI5fMQgGX6foJbfMQwxX6-oK_fMRBTX7yoNmfMRRnX-IoQ2fMRhp",
        "X_joVgfMRxUYChoaxfLSAlYFyog_fLSPXYIHooieLSdlYKuow_eLSrNYNmo6UeKS4JYQupEeeLTEYYUGpPaeLTP1YXtpbGeLTadYcwpnGeLTkNYgxp0GeLTtEYmLqBUeLT09YrwqPEeKT73YxfqdReKUBxY4jqrffKUGoY-gq6bfKUKcZEir",
        "JpfKUNKZL3rYrfKUOzZTOrn3fKUPXZamr3GfK.nTcKZb1r2ueLTbuZiOsCxeLTaaZnYsPIeLTYOZtusbBeMTVLZ0BsmueMTRSZ6QsyOeMTMkaAZs9deMTHCaGctIXeMTAuaNmtSieMS5paTatcpeMSx1aX1tmreMSpVadWtv0eMSgLairt4a",
        "dMSWZan0uAadMSMCasxuHydMSBJaxhuOfdMR1wa2EuUfdMRp8a6XuZxdMRdva9OuerdMRRMbBEuicdMREXbEqulZdMQ3UbGyun7dLQqFbJ4upRdLQcwbLfuqJdLQPXbM1uqLdLQB9bPKupAdLP0obP_unYdKPnabPWulSdKPaWbPruiAeKPN",
        "hbPwud6eKPA_bOXuZZeKO0ybN9uTveKOo9bMGuNseKOdlbKAuG8eKOSsbHtt_eeKOIVbFNt3WeLN-jbCgtumeLN1Ya-ZtloeLNs4a6HtcHeMNlEa1rtSEeMNeAaxGtHleMNXrarKs9CeMNSJamWsxweNNNbagNsmheNNJiaZ-sbBeNNGfaSd",
        "sPreNNEUaMGsDzeNNDAaFur30eNNCkZ_VrrxdMNDAZ47rfueMNEUZyjrTveMNGfZsNrH3eMNJiZl6q8JeMNNbZfrqwpeLNSJZawqlCeLNXrZUtqaIeLNeAZQAqPNeLNlEZKNqFFeLNs4ZFxp7DeLN1YZARpx6eMN-jY67ppUeMOIVY0jphtd",
        "NOSsYvmpaVdNOdlYq2pTodNOo9YlGpOAeNO0yYgypIueNPA_YctpEMeNPNhYaGpADeMPaWYXuo8tfMPnaYVmo6LfMP0oYTvo4efMQB9YTWo3OfLQPXYTNo2zfLQcwYTWo3OfLQqFYTvo4efLQ3UYUYo6kfLREXYVRo9efLRRMYXppAzfLRdv",
        "YZCpFUeLRp8YaqpKmeLR1wYchpQpeLSBJYenpXaeLSMCYg6pe3eLSWZYjbpm_dLSgLYmIpvvdLSpVYpAp5FdLSx1YsEqC_dLS5pYvRqNZeLTAuYz2qX5eLTHCY3VqjMeLTMkY8KqueeLTRSZBFq6FeLTVLZGFrF9eLTYOZLKrSDeLTaaZQRr",
        "eUeLTbuZVbrqreLTcKZb1r2ueL.pSb-VvYs_qSaxV0ytRNSZRV3dtZ4SUgV8stq3SRRV_PtzFSJIWEGuC2SERWGZuKUR5EWKtuYQRyyWMruerRk9WQQuqQRdeWR1uvYRNjWUju4LRFKWVqu7zQzwWXavBcQqyWYBvDcQYjWYvvFvQPXWY0vG",
        "BP9AWYevE4Pz7WYBvDcPq-WXavBcPZjWVqu7zPJDWTRu0BPBPWR1uvYO5wWQQuqQOr7WMruerOlpWKtuYQOacWGZuKUORQWBtt7GONdV_PtzFOKNV8stq3OFdV3dtZ4ODDVyFtIdOCwVvYs_qOD9Vp9suIOFdVnSsldOHiVkpsc5ONdVfgsM",
        "QORQVdCsEPOacVYWr1BOfzVWJrt4Or7VSErgqOypVQNrapPBPVM6rP9PJDVLerLUPZjVJFrDiPiKVIIrAcPz7VGuq75P9AVGSq6dQPXVF7q5TQhtVGSq6dQqyVGuq75QzwVHVq94RFKVJFrDiRNjVKMrHKRdeVM6rP9RsEVQNrapRyyVSErg",
        "qR5EVUDrnFSERVYWr1BSNdVdCsEPSRRVfgsMQSUgViDsUeSZRVnSsldSaxVp9suISb-VvYs_q.nRUeZm2rzUdMRT4Zqur7kdMRSIZvysDSdMRPOZzisLFdMRLOZ4YsSFdMRGMZ70sY5dNRAPaARseodNQ5caDQsj8dNQx6aHLsn_dNQpzaJl",
        "srcdNQhQaM5stddNQYYaOosuxdNQPXaQCsu9dNQGVaRFsuAdNP9eaQkssUdNP06aQ7spLdNPszaPwslWdNPlSaORsgjdNPefaLSsbOdNPYhaJSsUvdNPTgaF2sN7dNPPgaCOsGjdNPMmZ-fr-wdNPK1Z5br3CdMPKPZ1iruydMPK1Zxprmjd",
        "MPMmZt0redeMPPgZo2rXBeLPTgZlOrPqeLPYhZhyrI2eLPefZejrCveLPlSZblq9adLPszZY4q4_dLP06ZWeq1jdLP9eZUZqzJdLQGVZSpqx2dLQPXZRPqxqdLQYYZRbqyOdLQhQZQuq0SdLQpzZRkq3DdLQx6ZRhq7QdLQ5cZTArADdLRAP",
        "ZUxrFwdLRGMZWxrMQdLRLOZY_rTbdLRPOZcmrazdMRSIZfIri_dMRT4Zi9rrFdMRUeZm2rzUdM.nr63Vwsix3jKr6UV2KjB5iKr4rV7ojR3iKr18WBEjhriKryJWGdjxSiKrtSWLzkAniKrnYWRGkPliKrgeWVCkeYiKrYkWaLksehKrPuWf",
        "Nk6BhKrF-WkIlG-hKq7VWnqlTghKqv4WsWlfFhKqjqWvolqIhKqWtW0Bl0JhKqJGW3Al9hhKp63W50mGAgKpsGW8emNjgKpc1W-9mUIgKpNKW__mZ7gKo9IXCHmefgKos0XEDmiBgKocSXEhmksgKoLnXE0mmUgKn63XE6mm2gKnqIXE0mmU",
        "gKnZdXDRmk7gKnI7XCymiPfKm4nXA2meufKmolW-vmaKfKmY5W8bmUlfKmJpW59mOAfKl63W3TmGdfKlspW0el9-fKlfBWwPl00fKlSFWr2lqzfKlF2WoklfwfKk6ZWj4lULfKkvxWfFlH4fKkmBWaKk67fKkdKWVIktYfKkVRWOvkfheKkO",
        "XWJhkQ8eKkIdWEPkB9eKkDmV-5jyoeKj_yV4PjjQeKj9EVyzjTceKj7bVtVjDeeKj63Vn3izceKj7bVhIijpeJj9EVbqiTseJj_yVWOiD3eJkDmVQ1h0ReJkIdVLfhk8dJkOXVHdhVudJkVRVCPhHKdJkdKU9Hg5EdIkmBU5WgrSdIkvxU0b",
        "geVdIk6ZUw4gR0dIlF2UtegGAdHlSFUqMf69dHlfBUnDfwueHlspUkEfnWeGl63UigfepeGmJpUf3fXGeFmY5UepfQSeFmolUcVfKteEm4nUbefF7fEnI7UazfCLfDnZdUaVe_ffDnqIUaCe94gDn63UZ8e9VgDoLnUaCe94gDocSUble_Rh",
        "Eos0UcEfB8hEo9IUeAfFeiEpNKUgHfKCiFpc1UhKfP1iFpsGUjpfWajGp63UmSfd9jGqJGUpHfmcjHqWtUtWfvmjHqjqUwff51jIqv4UzxgE4jIq7VU4cgQdkIrF-U9QgcwkJrPuVA6gp8kJrYkVF8g3fjJrgeVLEhFljJrnYVQShUJjKrtS",
        "VUUhjWjKryJVZqhyrjKr18VfDiCSjKr4rVkfiSHjKr6UVp9iiEjKr63Vwsix3jK.nrHqVpIizOiLrHOVuAi_9iLrF6Vy4jMoiLrDvV3vjZMiLrAsV8jjlmiLq8zWAFjx_iLq4FWE0j94iLqyjWJfkJchLqsOWM1kU3hKqlJWRXkfnhKqdWWU",
        "ikqGhKqU2WXok0FhKqLrWb4k9QhKqB5WewlGDhKp3iWhglOMhKpspWkJlVpgKphRWmqlcYgKpVcWpCliYgKpJPWrRlnmgKo8sWsGlsPgKov4WuDlv2gKoi0Wully2gKoVmWu-l0_gKoIRWvMl2SgKn63WvRl2ugKnteWvMl2SgKngIWu-l0_",
        "fKnS6Wully2fKnF3WsylwEfKm5CWq1lsefKmsfWqAln0fKmgSWnxlimfKmUeWlZlcnfKmJFWi4lV3fKl-MWe_lOpfKlz1WcOlGffKlqDWYGk97fKlg5WVGk0hfKlYZWQwkqyfKlQlWMUkggfKlJgWJDkVieKlDMWEckKWeKk9qV_xj-yeKk4",
        "8V7Cjy5eKk1DV2QjmueKkyAVxbjaVeKkv0VskjNweKkugVntjBFeKkuEVi0i0WeKkugVfMinZeKkv0VaUiaueKkyAVVeiOKeJk1DVQpiBwdJk48VNIh1XdJk9qVIZhpedJlDMVE-hdrdJlJgVAXhSfdJlQlU9GhHhdJlYZU4qg9PdIlg5U1k",
        "gzRdIlqDUylgp4dIlz1UvtghFeIl-MUs9gY8eHmJFUqUgReeHmUeUnzgKveHmgSUmsgEheGmsfUkdf_TeGm5CUjof6qeGnF3Uhrf3DfFnS6UhJf0DfFngIUgwfx6fFnteUghfwnfEn63UgcfwLgEoIRUghfwngFoVmUgwfx6gFoi0UhJf0Dh",
        "Fov4Ui8f21hGo8sUk4f6bhGpJPUluf_FiGpVcUn9gETiHphRUqVgKSiHpspUs1gRBiHp3iUvegYfiIqB5UyPggojIqLrU2XgpMjIqU2U5XgymjJqdWU9tg8WjJqlJVA4hG1jJqsOVFahRljKqyjVIwhdAjKq4FVNbhokjKq8zVSKh0djKrAs",
        "VW9iAojKrDvVbxiNBjKrF6VfXiZ0jKrHOVkPimfiKrHqVpIizOiL.pqHeR4HjeZqGRR7WjwdqExR89j5ZqCsR-ikCNp8xSBmkTWp0pSEgkjmpvySF5krSpklSIdk5ppeSSJplAQpXlSKwlGcpI_SMulReo5DSOWlahowrSPBleQofQSQElkF",
        "oWTSQblmIoEESQ2logn63SQ6loznxrSQ2lognfcSQblmInWeSQElkFnFESPBleQm8rSOWlahmswSMulRemeKSKwlGcmXcSJplAQmLUSHNkypmF9SF5krSl8wSDFkbml49SBmkTWlzDR-ikCNlw9R89j5ZlukR5vjncluQR4HjeZlukR2fjVV",
        "lw9RzSjDZlzDRxsi6kl49RuoipbmBGRruiZMmF9RqWiRgmLURpBiKImXcRmlh8hmeKRleh2VmswRjghrUm8rRh4hiQnFERhNhehnNrRgphbVnfcRfzhWpnohRfihVLn63RfVhT_oNORfihVLoWTRfzhWpooERgphbVowrRhNhehpBLRiphmi",
        "pI_RjghrUpXlRleh2VpeSRmlh8hpklRnxiDIpvyRqWiRgp0pRruiZMp8xRuoipbqABRwJix5qExRzSjDZqGRR04jMVqHeR4HjeZ.no__Vcgi1fhKo_ZVgoi96hKo9oVjcjGahKo6uVnejOZhKo2uVqLjWJhKoxtVswjdUgKorvVvOjjygKok",
        "8VxijpbgKodbVzrjuJgKoVUV0YjyFgKoMwV2Kj0ugKoD5V2dj2dgKn63V2kj3CgKnx2V2dj2dgKno-V2Kj0ugKngaV0YjyFfKnYTVyajuXfKnQyVwRjppfKnJ_Vt9jkAfKnECVrfjdjfKm_AVo6jWXfKm7AVk9jO2fKm4GViMjGpfKm2WVfX",
        "i-IfKm1wVbQi1tfKm2WVYZitDfKm4GVUUikxfJm7AVRjiclfJm_AVNmiVDfJnECVLAiN3fJnJ_VIjiHafJnQyVGPiBxfJnYTVFWh80fJngaVDYh5HfIno-VBnh2efInx2VBTh0vfIn63VBMh0KgIoD5VBTh0vgIoMwVC3h2QgIoVUVDYh5Hg",
        "JodbVFWh80gJok8VHfiBigJorvVJziHLhJoxtVMRiNphJo2uVO2iU0hKo6uVSzicWhKo9oVVlikjhKo_ZVZqis1hKo__Vcgi1fhK.pdCjUilh0YdCLUlYiDtdBBUoKiTAc_HUq7iiNc8dUtrixUc5CUwZjARc04UzGjPCcwAU1vjdmcqZU4W",
        "jr5ckFU65j56cdEU9ZkHmcVZU_0kU8cNDVCLkh5cEFVEdkubb6gVGqk6gbwUVIxlGHbllVKzlRObaSVMulbybOfVOillzbCNVQQlvOa1eVR3l4DaoUVTXmAQaawVUvmH0aM1VV_mOtZ-mVXHmU6ZwDVYImabZhRVZAmfPZSPVZvmjVZDDVaX",
        "mmsYzsVa1mpTYkOVbLmrMYUsVbYmsUYFHVbcmssX1iVbYmsUXmAVbLmrMXWiVa1mpTXHMVaXmmsW3_VZvmjVWo-VZAmfPWaLVYImabWLoVXHmU6V9ZVV_mOtVveVUvmH0Vh7VTXmAQVUwVR3l4DVIBVQQlvOU7vVOillzUv8VMulbyUkpVKz",
        "lROUZ6VIxlGHUPvVGqk6gUGJVEdkubT9LVCLkh5T01U_0kU8TtKU9ZkHmTmKU65j56Tf2U4Wjr5TaPU1vjdmTVWUzGjPCTRMUwZjARTNxUtrixUTLHUq7iiNTJNUoKiTATIEUlYiDtTHrUilh0YTIEUfyhlETJNUdAhVxTLHUaPhGkTNxUXf",
        "g3dTRMUUxgogTVWUSFgZuTaPUPbgLLTf2UM0f84TmKUKRfu3TtKUHxfhKT01UFWfT1T9LUC_fG4UGJUAte6WUPvT-geuRUZ6T8ZeiqUkpT6YeXjUv8T4ceM_U7vT2oeC-VIBT06d5iVUwTzTdwuVh7TxzdohVveTwbdg9V9ZTvLdaEWLoTuD",
        "dT2WaLTtCdOVWo-TsKdJiW3_TrbdFcXHMTq0dCFXWiTqVc_dXmATp_c9lX1iTpyc8dYFHTpuc8FYUsTpyc8dYkOTp_c9lYzsTqVc_dZDDTq0dCFZSPTrbdFcZhRTsKdJiZwDTtCdOVZ-mTuDdT2aM1TvLdaEaawTwbdg9aoUTxzdoha1eTzT",
        "dwubCNT06d5ibOfT2oeC-baST4ceM_bllT6YeXjbwUT8Zeiqb6gT-geuRcEFUAte6WcNDUC_fG4cVZUFWfT1cdEUHxfhKckFUKRfu3cqZUM0f84cwAUPbgLLc04USFgZuc5CUUxgogc8dUXfg3dc_HUaPhGkdBBUdAhVxdCLUfyhlEdCjUil",
        "h0Y.ndCjVUZhrUhJdCLVYch6ahJdBBVdviJPhJc_HVhxiYOhJc8dVnDim3hJc5CVrBi1mhJc04VwPjD6hJcwAV1ajSAhJcqZV6ijf2hJckFV-WjtohKcdEWDXj63hKcVZWITkHvhKcNDWL7kUdhKcEFWQukgigKb6gWVdksKgKbwUWY0k3ig",
        "KbllWdXlCLgKbaSWgjlMhgKbOfWk5lWFgKbCNWn4lfRgKa1eWqvln4gKaoUWuwlvngKaawWxZl28gKaM1Wz6l9mgKZ-mW2TmDlgKZwDW4kmI4gKZhRW5cmNrgKZSPW7cmRigKZDDW9UmUrgKYzsW9ymXSgKYkOW-ImZKfKYUsW_mmaEfKYFH",
        "W_qmacfKX1iW_mmaEfKXmAW_ZmY8fKXWiW_DmXEfKXHMW9UmUrfKW3_W8tmRUfKWo-W79mNOfKWaLW50mIpfKWLoW40mDIfKV9ZW2bl9JeKVveWz6l2feKVh7WxRlvKeKVUwWuhlnMeKVIBWs6leXeKU7vWp8lVKeKUv8Wm2lLYeKUkpWjql",
        "BCeKUZ6WfIk2ZeKUPvWbwkrBeKUGJWYSkfKdKT9LWUwkS3dKT01WRIkGIdKTtKWMLj5QdKTmKWIbjrzdKTf2WEnjeAdKTaPWAwjP8dKTVWV7ljB2dKTRMV3oizTdKTNxVzpikkcKTLHVvoiVscKTJNVrniGucKTIEVnkh3qcKTHrVjghokcJ",
        "TIEVfdhZecJTJNVbahKacJTLHVXYg7bcJTNxVTYgsjcJTRMVQqgdmbJTVWVMtgPDbITaPVIygAubITf2VGMfybbITmKVCYfkpbITtKU_4fW9bHT01U8MfJ2bHT9LU51e85bHUGJU2TewlcHUPvU0GekgcGUZ6UwueZIcGUkpUuseOBcGUv8U",
        "sxeDdcGU7vUpsd5rcFVIBUn-dwPcFVUwUlGdnpcFVh7UjndfccFVveUg-dYHcEV9ZUfudROdEWLoUdVdLPdEWaLUcVdFudEWo-UaMdBJdEW3_UZcc9EdDXHMUXkc57dDXWiUXGc3UeDXmAUVfc1qeDX1iUVSc0ieDYFHUT9c0ZeDYUsUSxc1",
        "AeCYkOUS-c2IeCYzsUSDc4OfCZDDUSic62fCZSPUR4c-cfCZhRUSodChfCZwDUSPdHkfCZ-mUTQdNFgCaM1UTHdThgCaawUUYdaagDaoUUUfdiNgDa1eUV_dqZgDbCNUXldzOgEbOfUYDd84gEbaSUZ3eG5hEbllUbyeRehFbwUUd0eckhFb",
        "6gUf7eoLhFcEFUjZe0ChGcNDUlrfAkhGcVZUoCfNhhGcdEUrufaohHckFUuNfoUhHcqZUyBf2GhHcwAU14gELhHc04U5zgSfhHc5CU9wghChIc8dVBvgvxhIc_HVFvg-phIdBBVLChNZhIdCLVPFhcdhIdCjVUZhrUhJ.rco9UnfhzfgFcom",
        "UqEiBlgFcnjUsniPogFclzUvKidngFcjWUxsirggFcgNU0Mi5QgFccYU2rjG1gFcX5U5HjUOgFcSvU7gjhXgFcM7U92juQgFcGfVAJj61gFb_bVCYkHGgFb3xVEikTAgFbvhVGpkehgFbmtVIqkpogFbdWVKmk0TgFbTeVMdk-hgFbJGVOPl",
        "IPgFa-QVP6lRcgFay9VRflaHgFanQVS9liOgFabJVUVlpwgFaOsVVmlwtgFaB5VWwl3CgFZ0zVXzl8wgFZnbVYumB1gFZZ1VZhmGPgFZMBVaNmKAgFY-DVaxmNGgFYv8VbNmPggFYhuVbhmROgFYTcVbtmSRgFYFHVbxmSngFX2zVbtmSRgF",
        "XogVbhmROgFXaSVbNmPggFXMLVaxmNGgFW-NVaNmKAgFWwZVZhmGPgFWizVYumB1gFWVbVXzl8wgFWIVVWwl3CgFV7iVVmlwtgFVvFVUVlpwgFVi-VS9liOgFVXRVRflaHgFVL-VP6lRcgFVBIVOPlIPgFU2wVMdk-hgFUs4VKmk0TgFUjhV",
        "IqkpogFUatVGpkehgFUSdVEikTAgFUKzVCYkHGgFUDvVAJj61gFT9TU92juQgFT3fU7gjhXgFTyVU5HjUOgFTt2U2rjG1gFTqBU0Mi5QgFTm4UxsirggFTkcUvKidngFTirUsniPogFThoUqEiBlgFThRUnfhzfgFThoUk7hlagFTirUiXhX",
        "WgFTkcUf0hJXgFTm4UdTg7egFTqBUaygtugFTt2UYUggJgFTyVUV4gSxgFT3fUTfgFngFT9TURJf4vgFUDvUO2fsJgFUKzUMnff4gFUSdUKcfT-gFUatUIWfIdgFUjhUGVe9WgFUs4UEYeyrgFU2wUCheoegFVBIUAweewgFVL-T_FeVjgFV",
        "XRT9geM4gFVi-T8BeExgFVvFT6pd9OgFV7iT5Zd2RgFWIVT4Pdv8gFWVbT3MdqOgFWizT2RdlKgFWwZT1edgvgFW-NT0ydc-gFXMLT0OdZ5gFXaSTzydXfgFXogTzedVwgFX2zTzRdUugFYFHTzNdUYgFYTcTzRdUugFYhuTzedVwgFYv8Tz",
        "ydXfgFY-DT0OdZ5gFZMBT0ydc-gFZZ1T1edgvgFZnbT2RdlKgFZ0zT3MdqOgFaB5T4Pdv8gFaOsT5Zd2RgFabJT6pd9OgFanQT8BeExgFay9T9geM4gFa-QT_FeVjgFbJGUAweewgFbTeUCheoegFbdWUEYeyrgFbmtUGVe9WgFbvhUIWfId",
        "gFb3xUKcfT-gFb_bUMnff4gFcGfUO2fsJgFcM7URJf4vgFcSvUTfgFngFcX5UV4gSxgFccYUYUggJgFcgNUaygtugFcjWUdTg7egFclzUf0hJXgFcnjUiXhXWgFcomUk7hlagFco9UnfhzfgF.rT21UTxgHMgFUZVUdGgFfgFU72UlJgECgF",
        "VS2UpzgDLgFV1WUvvgCGgFWX2U0ZgBQgFW6XU3ygAogFXc3U55gAQgFX_XU6wgAGgFYh3U6VgALgFZEYU4ogAfgFZm4U1qgBBgFaJYUxbgBygFar4Ur7gCzgFbOZUlJgECgFbw5UdGgFfgFcTZUTxgHMgF.rWXCT3FdplgFWXCUGleJ1gFWX",
        "CUUzeqUgFWXCUhxfLBgFWXCUptfg9gFWXCU0igCDgFWXCU-HgjYgFWXCVGahE8gFWXCVNchmvgFWXCVTMiIwgFWXCVXrirBgFWXCVa5jNggFWXCVc2jwOgFWXCVdhkTKgFWXCVc7k2WgFWXCVbDlZwgFWXCVX6l9ZgF.rT21U7NjfygFUZVV",
        "EijeGgFU72VMljcogFVS2VRPjbygFV1WVXLjasgFWX2Vb1jZ2gFW6XVfOjZPgFXc3VhWjY2gFX_XViMjYsgFYh3VhxjYxgFZEYVgEjZFgFZm4VdGjZngFaJYVY3jaZgFar4VTXjbZgFbOZVMljcogFbw5VEijeGgFcTZU7NjfygF.rZzMT3F",
        "dplgFZzMUGleJ1gFZzMUUzeqUgFZzMUhxfLBgFZzMUptfg9gFZzMU0igCDgFZzMU-HgjYgFZzMVGahE8gFZzMVNchmvgFZzMVTMiIwgFZzMVXrirBgFZzMVa5jNggFZzMVc2jwOgFZzMVdhkTKgFZzMVc7k2WgFZzMVbDlZwgFZzMVX6l9Zg",
        "F.pUxzfVVcl9UymffMcxpU0jfoWc9xU2CfshdD8U37fwNdKOU6TfzJdQlU9Jf1AdW-VAbf1hddQVECf0ndjTVH1fyWdpDVLqfvBdudVS_fmWd4jVZxfcXeCDVgGfRueLMVpFfAyeYCVx5euyejeV32eiSeqLWEfeI8e2MWLmd9Ce8oWPdd3n",
        "fARWTjdyrfESWX5duRfIoWchdqUfNMWmsdjVfWJWyQddOfd8W4ldakfhMW_QdYSfj8XGPdWbfmLXNedVAfn5XcedTZfp3XrydTBfqcYC4dTEfqYYSRdSrfqpY4qdQVfseZPudPOfs8ZfGdOgfspZuRdNDfroZ1pdLwfqrZ8qdJ8fpRaDFdHh",
        "fnMaIpdEgfkOaNJdA_fgRaQfc9JfbXaSwc5IfVxaUIc09fPxaVNcrzfDyaVSchVe4oaUacKxejyaTscFJeevaSYb_reZ1aQLb6leVIaM3b2GeQwaIZbyceM3aC1bvteJmZ8abtyeHDZ1ZbsgeFJZmdbrHeC7ZXJbqqeCAZHxbqxeBfYR_btu",
        "d_CXrhbuSd_EXcNbu_d-0XNObxKd9ZXF_by_d8FW_Ab1Xd6XW4Wb4Sd4PWyBb7sd1xWmfcDydwCWcUcNJdpfWTUcW4dh5WLScgKdYzWHlckhdTuWAqcs3dI1V0Ec9vcyZVuFdG-cnpVlJdVzcYWVb7dlTcJ8VVWdwHcBRVOWd7lb6IVKueBn",
        "b3fVHHeH2b1wVDoeOQb1IVAXeUwb1tU9bebPb3fU63ehnb6SU4ten1b97U1fezycGxUzXe_UcQsUyGfKmcbCUxzfVVcl9.prOMfVVcl9rNZffMcxprLcfoWc9xrJ9fshdD8rIDfwNdKOrFsfzJdQlrC2f1AdW-q_jf1hddQq78f0ndjTq4Jf",
        "yWdpDq0VfvBdudqs_fmWd4jqmNfcXeCDqf5fRueLMqW5fAyeYCqOFeuyejeqIJeiSeqLp7feI8e2Mp0Yd9Ce8opwhd3nfARpsbdyrfESpoFduRfIopjddqUfNMpZSdjVfWJpNvddOfd8pHadakfhMpAvdYSfj8o5vdWbfmLoygdVAfn5ojgd",
        "TZfp3oUMdTBfqcn9GdTEfqYntudSrfqpnHUdQVfsemwQdPOfs8mg5dOgfspmRtdNDfromKWdLwfqrmDVdJ8fpRl85dHhfnMl3VdEgfkOly1dA_fgRlvfc9JfbXltPc5IfVxlr3c09fPxlqxcrzfDylqtchVe4olrkcKxejylsTcFJeevltnb",
        "_reZ1lv0b6leVIlzHb2GeQwl3mbyceM3l9JbvteJmmDlbtyeHDmKmbsgeFJmZhbrHeC7mo1bqqeCAm4ObqxeBfnt_btud_CoUdbuSd_Eojxbu_d-0oywbxKd9Zo5_by_d8FpA-b1Xd6XpHpb4Sd4PpN9b7sd1xpZgcDydwCpjrcNJdpfpsqc",
        "W4dh5p0scgKdYzp4ZckhdTup_Ucs3dI1qL6c9vcyZqR5dG-cnpqa1dVzcYWqkEdlTcJ8qqodwHcBRqxod7lb6Iq1QeBnb3fq43eH2b1wq8XeOQb1Iq_oeUwb1trCkebPb3frFHehnb6SrHRen1b97rKgezycGxrMne_UcQsrN4fKmcbCrOMf",
        "VVcl9.pTK3bnBU4TTLMbrwU-ETM3b0uVKNTPVb9rVWYTSVcGRVisTVycN4VvgTXqcRJV2ITbpcWmWD1Tf0cauWR-TkEcd-WgWT1WcoXXaZT-ScuFX3OUHgc0wYTwUREc77YwEUdidEOZTaUledHxZotUq-dJMZ28UwpdJkaFJU5YdIQaaXVC",
        "IdEoavSVIAdBAa88VN7c8MbKNVT5c2bbXFVdDcsFbpbVpsccJcAaVzocPhcQ6V-OcDRchSWFzb7mcsMWN9b0ic3EWbtbqsdGmWmJbkddP0WxwbendXxW-jbZjdeMXFXbXbdgyXTqbUKdkpXbEbTCdl8XqLbR0dnXX5ebRsdnkYYIbSudmgYn",
        "ebS0dmVY2ybSOdmyZc9bPCdobZsFbNgdnnZzebMadmjZ6jbK2dk_aBFbIqdi0aGybFydf1aLbbCUdb7aO5a-edXIaRQa6cdRmaSsa2SdLpaTeax5dFmaT1atMc_raT5aiyc0iaS-aMMcf3aQ-aBGcV5aO3Z8AcRGaLsZ3gcMmaHWZzxcIlaB",
        "4Zw2cFRZ7hZurcCyZ0jZtIcBBZtNZsFb_yZeHZrSb-NY_lZszb7yYonZt7b62YZSZt7b7AX6oZtAb8NXrVZtOb8PXjuZtwb74XUxZv6b6PXGZZzwb3NW48Z5Sby3WsnaAXbtdWm5aEabqeWcSaNYbkHWXZaSQbg1WOVacibaCWGDam3bSdWC",
        "KarybOLV61a0tbEeV3ba4Ya--V0Na7Za4_VuPa_sar2VotbCjad7VmGbDeaW0Ve7bEfaBDVYQbEBZrDVUIbCnZcXVMba-FY-_VG8a5iYpIVAHaxYYMVU5caoVXvwUqxaP6WwyUjpaE_WU9UfxZ_9WHBUdnZ9xWABUYxZ6QVx9UTSZ3_Vj8UQ",
        "RZ3iVdBUNCZ3tVWQUJnZ4oVPuUGAZ6bVJiUCRZ9JVDxT-daAqU-ZT6paE0U5YTzJaOUUwGTr4aY3UnyToTaegUkJTkwakaUhBThNaqjUelTdraw5UdBTaNa3VUcgTW4a9yUdLTTxbEIUfBTRCbKWUh5TOvbQcUlhTM8bWdUppTLsbcUUuHTL",
        "Abh4Uy-TK3bnBU4T.ps1HbnBU4Ts0ybrwU-EszHb0uVKNswpb9rVWYstpcGRVissqMcN4VvgsoUcRJV2IskVcWmWD1sgKcauWR-sb7cd-WgWsKocoXXaZsBscuFX3Or4ec0wYTwru6c77YwEriddEOZTarahdHxZotrVBdJMZ28rPVdJkaFJ",
        "rGndIQaaXq92dEoavSq3_dBAa88qyEc8MbKNqsFc2bbXFqi7csFbpbqWTccJcAaqMWcPhcQ6qBwcDRchSp6Mb7mcsMpyBb0ic3EpkSbqsdGmpZ1bkddP0pOPbendXxpBcbZjdeMo6obXbdgyosUbUKdkpok6bTCdl8oVzbR0dnXoGgbRsdnk",
        "nn2bSudmgnYhbS0dmVnJMbSOdmymjBbPCdobmT5bNgdnnmMhbMadmjmFcbK2dk_l-5bIqdi0l5NbFydf1l0kbCUdb7lxGa-edXIluva6cdRmltSa2SdLplshax5dFmlsKatMc_rlsFaiyc0iltBaMMcf3lvAaBGcV5lxHZ8AcRGl0SZ3gcMm",
        "l4pZzxcIll-GZw2cFRmEdZurcCymLcZtIcBBmSxZsFb_ymh4ZrSb-NnAaZszb7ynXXZt7b62nmsZt7b7AoFWZtAb8NoUqZtOb8PocQZtwb74orOZv6b6Po5lZzwb3NpHCZ5Sby3pTXaAXbtdpZGaEabqepjsaNYbkHpolaSQbg1pxpacibaC",
        "p58am3bSdp91arybOLqFKa0tbEeqIka4Ya--qLya7Za4_qRwa_sar2qXSbCjad7qZ4bDeaW0qhDbEfaBDqnvbEBZrDqr2bCnZcXqzja-FY-_q5Da5iYpIq_4axYYMVrGiaoVXvwrVNaP6WwyrcWaE_WU9rgOZ_9WHBriYZ9xWABrnNZ6QVx9",
        "rssZ3_Vj8rvtZ3iVdBry8Z3tVWQr2YZ4oVPur5-Z6bVJir9uZ9JVDxsBhaAqU-ZsFWaE0U5YsM1aOUUwGsUGaY3UnysXraegUkJsbPakaUhBsexaqjUelsiTaw5UdBslxa3VUcgspHa9yUdLssNbEIUfBsu8bKWUh5sxPbQcUlhszCbWdUpp",
        "s0SbcUUuHs0-bh4Uy-s1HbnBU4T"].joined()
    /// Filled shapes for the front and back views, for parts whose edge changes as the model turns.
    static let resting: [String: String] = [
        "frontLB": "312.0,199.8,328.0,199.8,345.5,202.8,344.8,215.8,330.8,215.2,306.5,215.5,291.0,216.8,280.8,218.5,279.0,218.5,275.2,219.5,269.5,220.2,266.8,221.2,262.8,222.0,262.0,222.5,259.0,223.0," +
        "258.2,223.5,255.2,224.0,252.8,225.0,250.8,225.2,245.0,227.2,244.0,227.2,240.2,228.5,239.8,229.0,236.0,230.0,235.5,230.5,234.8,230.5,234.2,231.0,233.5,231.0,233.0,231.5,232.2,231.5," +
        "231.8,232.0,231.0,232.0,230.5,232.5,229.8,232.5,224.2,235.0,211.5,239.0,210.5,239.8,205.5,239.5,205.5,237.8,209.5,233.8,210.0,233.8,211.2,232.2,211.8,232.2,212.8,231.0,213.2,231.0," +
        "217.2,227.2,220.8,225.2,221.2,224.5,221.8,224.5,224.2,222.5,225.5,222.2,225.8,221.8,227.2,221.2,227.5,220.8,229.0,220.2,229.2,219.8,230.8,219.2,231.0,218.8,232.5,218.2,233.8,217.2," +
        "237.0,216.2,238.0,215.5,238.8,215.5,244.2,213.0,247.8,212.0,249.5,211.0,267.8,206.0,270.5,205.8,286.2,202.5,305.5,200.2,312.0,200.0",
        "frontRB": "572.0,199.8,588.0,199.8,613.8,202.5,620.2,204.0,632.2,206.0,640.2,208.0,648.0,210.5,649.0,210.5,651.0,211.5,652.5,211.8,653.0,212.2,657.2,213.5,659.0,214.5,659.8,214.5,660.8,215.2," +
        "662.8,215.8,663.8,216.5,664.5,216.5,665.5,217.2,666.2,217.2,668.8,218.5,669.0,219.0,671.8,220.2,672.0,220.8,673.0,221.0,674.5,222.2,675.8,222.5,676.0,223.0,678.8,224.5,679.2,225.2," +
        "682.8,227.2,685.2,229.8,685.8,229.8,686.8,231.0,687.2,231.0,688.2,232.2,688.8,232.2,690.0,233.8,690.5,233.8,690.2,239.2,688.2,239.2,687.0,238.5,677.0,235.5,676.5,235.0,675.0,234.8," +
        "673.2,233.8,664.5,230.8,662.8,229.8,649.2,225.2,647.2,225.0,646.5,224.5,643.5,224.0,642.8,223.5,639.8,223.0,639.0,222.5,636.0,222.0,633.2,221.0,632.0,221.0,631.0,220.5,629.8,220.5," +
        "628.8,220.0,627.5,220.0,626.5,219.5,619.0,218.0,593.5,215.5,569.2,215.2,555.5,215.8,555.0,209.8,555.2,202.5,572.0,200.0",
        "backLB": "573.8,199.8,587.5,199.8,592.2,200.5,604.5,201.5,606.0,202.0,621.8,204.2,641.2,208.8,657.8,214.0,668.8,219.5,669.0,220.0,671.0,220.8,673.0,222.2,675.0,223.0,676.2,224.2,676.8,224.2," +
        "678.8,226.0,679.2,226.0,681.0,227.8,681.5,227.8,682.0,228.5,682.5,228.5,686.2,232.0,686.8,232.0,687.8,233.2,688.2,233.2,689.2,234.5,689.8,234.5,691.0,236.0,691.5,236.0,693.5,238.0," +
        "694.0,238.0,697.2,241.5,697.8,241.5,713.2,258.0,713.2,260.0,712.5,260.5,712.5,261.0,711.8,261.5,711.8,262.0,711.0,262.5,711.0,263.0,710.2,263.5,709.5,265.0,707.2,265.2,704.0,262.5," +
        "703.5,262.5,703.0,261.8,702.5,261.8,702.0,261.0,701.5,261.0,701.0,260.2,700.5,260.2,700.2,259.8,696.8,257.8,696.2,257.0,695.8,257.0,695.5,256.5,695.0,256.5,694.8,256.0,694.2,256.0," +
        "694.0,255.5,693.5,255.5,693.2,255.0,692.8,255.0,692.5,254.5,692.0,254.5,688.0,251.5,687.0,251.2,686.8,250.8,686.2,250.8,682.2,247.8,681.2,247.5,681.0,247.0,676.8,244.8,675.8,243.8," +
        "671.0,241.2,670.8,240.8,668.8,240.2,667.8,239.5,667.0,239.5,661.2,236.8,660.2,236.8,654.0,234.8,644.5,233.8,631.0,233.5,613.2,232.5,598.8,230.5,596.5,230.0,595.5,229.2,581.8,226.8," +
        "571.0,226.2,567.2,226.8,555.8,227.0,555.0,215.8,555.0,202.2,573.8,200.0",
        "backRB": "312.8,199.8,326.2,199.8,345.5,202.2,345.5,208.0,345.0,208.0,344.8,210.8,344.0,227.0,333.0,226.8,329.0,226.2,318.5,226.8,311.8,227.8,305.8,229.2,304.2,229.2,303.5,229.8,298.8,230.8," +
        "286.8,232.2,269.0,233.2,255.5,233.5,246.0,234.5,239.8,236.5,238.8,236.5,238.2,237.0,237.5,237.0,236.5,237.8,235.8,237.8,234.8,238.5,234.0,238.5,233.0,239.2,232.2,239.2,231.2,240.0," +
        "229.5,240.5,229.2,241.0,224.5,243.5,222.0,245.5,221.0,245.8,219.2,247.2,218.2,247.5,216.5,249.0,215.5,249.2,213.8,250.8,212.8,251.0,211.0,252.5,210.0,252.8,209.8,253.2,207.8,254.2," +
        "207.5,255.0,207.0,255.0,206.8,255.5,204.0,257.0,203.5,257.8,203.0,257.8,202.8,258.2,199.2,260.2,198.8,261.0,198.2,261.0,197.8,261.8,197.2,261.8,196.8,262.5,196.2,262.5,193.0,265.2," +
        "191.0,265.2,190.5,264.2,189.8,263.8,189.8,263.2,189.0,262.8,189.0,262.2,188.2,261.8,188.2,261.2,187.5,260.8,187.5,260.2,186.8,259.8,186.8,258.0,195.2,249.2,195.2,248.8,198.8,245.5," +
        "198.8,245.0,202.2,241.5,202.8,241.5,206.0,238.0,206.5,238.0,207.5,236.8,209.0,236.0,210.2,234.5,210.8,234.5,211.8,233.2,212.2,233.2,213.2,232.0,213.8,232.0,215.0,230.5,215.5,230.5," +
        "217.5,228.5,218.0,228.5,218.5,227.8,219.0,227.8,220.8,226.0,221.2,226.0,221.8,225.2,223.8,224.2,225.0,223.0,227.0,222.2,227.2,221.8,231.0,220.0,231.2,219.5,242.2,214.0,258.8,208.8," +
        "278.2,204.2,294.0,202.0,295.5,201.5,312.8,200.0",
        "backLT": "600.2,230.5,602.5,230.5,614.5,232.2,651.5,234.0,661.2,236.2,666.0,238.5,666.8,238.5,667.8,239.2,668.5,239.2,669.5,240.0,670.2,240.0,671.5,241.0,672.5,241.2,672.8,241.8,673.8,242.0," +
        "674.0,242.5,675.0,242.8,675.2,243.2,676.2,243.5,676.5,244.0,677.5,244.2,678.5,245.2,679.5,245.5,679.8,246.0,680.8,246.2,681.8,247.2,682.8,247.5,683.0,248.0,683.5,248.0,686.8,250.5," +
        "687.8,250.8,688.0,251.2,688.5,251.2,692.5,254.2,693.8,254.5,694.0,255.0,697.5,257.0,698.0,257.8,701.5,259.8,702.0,260.5,702.5,260.5,703.0,261.2,703.5,261.2,707.0,264.2,707.5,264.2," +
        "708.2,265.0,708.5,266.8,709.2,278.0,709.2,292.8,708.2,300.8,706.2,307.5,704.8,310.2,704.8,311.2,704.0,311.8,703.8,312.5,703.2,312.5,702.2,314.8,700.0,317.0,698.8,317.5,698.0,318.5," +
        "697.5,318.5,697.0,319.2,696.5,319.2,694.2,321.0,693.5,321.0,692.5,321.8,686.8,323.8,683.8,324.2,672.0,324.0,663.0,321.2,656.5,318.0,655.8,317.0,655.2,317.0,655.0,316.5,654.5,316.5," +
        "654.2,316.0,650.8,314.0,650.2,313.2,649.8,313.2,647.0,310.5,645.5,309.8,641.2,305.5,641.2,305.0,638.8,302.2,638.8,301.5,637.8,300.2,637.2,298.8,636.8,298.5,636.5,297.5,636.0,297.2," +
        "634.5,294.2,634.0,294.0,631.5,289.0,631.5,288.2,626.8,279.2,626.8,278.5,624.0,273.5,623.8,271.2,619.5,259.0,618.8,255.5,614.5,246.8,613.8,246.5,613.8,246.0,611.0,243.0,611.0,242.5," +
        "609.8,241.5,609.0,240.0,603.2,234.5,602.8,234.5,601.8,233.5,601.8,233.0,600.2,232.2,600.2,230.8",
        "backRT": "297.8,230.2,300.0,230.2,300.0,232.0,298.5,232.8,298.5,233.2,297.5,234.2,297.0,234.2,295.0,236.5,294.5,236.5,292.0,239.2,291.0,239.8,290.2,241.2,287.8,243.8,287.8,244.2,286.2,246.0," +
        "285.2,248.5,284.5,249.0,284.2,250.0,283.5,250.8,283.5,251.5,281.2,256.2,280.8,259.0,276.5,271.2,276.0,274.0,264.0,298.0,263.2,298.5,261.2,302.0,258.8,304.8,258.0,306.2,250.5,313.2," +
        "249.0,313.8,248.8,314.2,246.0,315.8,246.0,316.2,245.0,317.0,244.2,317.0,243.5,317.8,242.0,318.2,241.8,318.8,239.2,320.0,238.5,320.0,237.0,321.0,229.5,323.5,226.2,324.0,216.2,324.0," +
        "213.2,323.5,207.5,321.5,205.2,320.2,204.2,320.2,198.8,315.8,197.8,314.0,196.5,313.0,196.5,312.2,195.8,311.5,195.5,310.5,194.8,310.0,193.5,307.5,191.2,299.5,190.5,292.8,190.5,278.0," +
        "191.5,265.2,193.2,264.2,193.8,263.5,194.2,263.5,194.8,262.8,195.2,262.8,195.8,262.0,196.2,262.0,196.8,261.2,197.2,261.2,197.8,260.5,198.2,260.5,198.8,259.8,202.2,257.8,202.8,257.0," +
        "203.2,257.0,203.5,256.5,204.0,256.5,204.2,256.0,204.8,256.0,205.0,255.5,205.5,255.5,209.5,252.5,210.5,252.2,212.2,250.8,213.2,250.5,215.0,249.0,216.0,248.8,217.8,247.2,218.8,247.0," +
        "221.2,245.0,222.2,244.8,224.0,243.2,228.8,240.8,229.8,239.8,230.5,239.8,231.5,239.0,232.2,239.0,233.2,238.2,234.0,238.2,238.8,236.0,248.5,233.8,285.5,232.0,295.5,230.5,297.8,230.5",
        "frontup": "328.9,403.9,331.8,402.9,334.8,402.1,337.8,401.4,340.8,400.9,343.9,400.5,346.9,400.3,350.0,400.2,353.1,400.3,356.1,400.5,359.2,400.9,362.2,401.4,365.2,402.1,368.2,402.9,371.1,403.9," +
        "371.8,441.0,328.4,441.0",
        "frontdown": "329.2,521.4,332.2,522.3,335.1,523.1,338.1,523.8,341.1,524.3,344.2,524.7,347.2,524.9,350.3,525.0,353.4,524.9,356.4,524.7,359.5,524.3,362.5,523.8,365.5,523.1,368.4,522.3,371.3,521.4," +
        "371.8,484.3,328.4,484.3",
        "frontleft": "291.2,441.7,290.2,444.6,289.4,447.5,288.8,450.5,288.3,453.5,287.9,456.6,287.7,459.6,287.6,462.7,287.7,465.8,287.9,468.8,288.3,471.9,288.9,474.9,289.5,477.9,290.4,480.8,291.4,483.7," +
        "328.4,484.3,328.4,441.0",
        "frontright": "409.0,441.7,410.0,444.6,410.8,447.5,411.5,450.5,412.0,453.5,412.4,456.6,412.6,459.6,412.7,462.7,412.7,462.7,412.6,465.8,412.4,468.8,412.0,471.9,411.5,474.9,410.8,477.9,410.0,480.8," +
        "409.0,483.7,371.8,484.3,371.8,441.0"]
}
