# Referensi Riset Red Bean

Daftar pustaka dan referensi eksternal/independen untuk program riset Red Bean.
Daftar ini adalah **titik awal** (sesuai `source/comparement.md` §38): verifikasi setiap klaim,
metodologi, dan lisensi sebelum dikutip dalam publikasi formal.

## 1. Dokumen internal (sumber asli — abadi)

| Dokumen | Keterangan |
|---|---|
| `source/masterprompt.md` | Spesifikasi asal RB1 (identik dengan `MASTER_PROMPT.md`) |
| `source/comparement.md` | *RB-MASTER-RESEARCH-001* rev 1.0.0 — laporan riset induk RB1 → RB5+ |
| `PLAN_RB1.md` | Rencana tugas M2–M6 RB1 |
| `reports/RB1_REPORT.md` | Laporan empiris RB1 v0.1.0 (dihasilkan `scripts/report.sh` di CI) |
| `docs/research/RB_RESEARCH_PROGRESS.md` | Tabel progres riset lintas generasi |
| `docs/research/BENCHMARK_ANALYSIS.md` | Analisis benchmark terkini |
| `docs/research/RB1_ANALYSIS_AND_RB3_COMPARISON.md` | Analisis RB1 + perbandingan RB3 (2026-12-23) |

## 2. Routing, sparse experts, dan pembelajaran linear

- Rosenblatt, F. (1958). *The perceptron: a probabilistic model for information storage and organization in the brain.* Psychological Review, 65(6), 386–408. https://doi.org/10.1037/h0042519
- Collins, M. (2002). *Discriminative training methods for hidden Markov models: Theory and experiments with perceptron algorithms.* EMNLP 2002. https://aclanthology.org/W02-1001/
- Shazeer, N., Mirhoseini, A., Maziarz, K., Davis, A., Le, Q., Hinton, G., Dean, J. (2017). *Outrageously Large Neural Networks: The Sparsely-Gated Mixture-of-Experts Layer.* arXiv:1701.06538. https://arxiv.org/abs/1701.06538
- Fedus, W., Zoph, B., Shazeer, N. (2022). *Switch Transformers: Scaling to Trillion Parameter Models with Simple and Efficient Sparsity.* JMLR 23(120). arXiv:2101.03961. https://arxiv.org/abs/2101.03961

## 3. Logika simbolik, neuro-simbolik, dan sintesis program

- Horn, A. (1951). *On sentences which are true of direct unions of algebras.* Journal of Symbolic Logic, 16(1), 14–21. https://doi.org/10.2307/2268661
- Petersen, F., Borgelt, C., Kuehne, H., Deussen, O. (2022). *Deep Differentiable Logic Gate Networks.* NeurIPS 2022. arXiv:2210.08277. https://arxiv.org/abs/2210.08277
- Petersen, F., Borgelt, C., Kuehne, H., Deussen, O. (2024). *Convolutional Differentiable Logic Gate Networks.* NeurIPS 2024. arXiv:2411.04732. https://arxiv.org/abs/2411.04732
- Ellis, K., Wong, C., Nye, M., Sablé-Meyer, M., Morales, L., Hewitt, L., Cary, L., Solar-Lezama, A., Tenenbaum, J. B. (2021). *DreamCoder: Bootstrapping Inductive Program Synthesis with Wake-Sleep Library Learning.* PLDI 2021. arXiv:2006.08381. https://arxiv.org/abs/2006.08381
- Granmo, O.-C. (2018). *The Tsetlin Machine – A Game Theoretic Bandit Driven Approach to Optimal Pattern Recognition with Propositional Logic.* arXiv:1804.01508. https://arxiv.org/abs/1804.01508

## 4. Memori eksternal, retrieval, dan agen

- Graves, A., Wayne, G., Danihelka, I. (2014). *Neural Turing Machines.* arXiv:1410.5401. https://arxiv.org/abs/1410.5401
- Graves, A., Wayne, G., Reynolds, M., et al. (2016). *Hybrid computing using a neural network with dynamic external memory.* Nature 538, 471–476. https://doi.org/10.1038/nature20101
- Lewis, P., Perez, E., Piktus, A., et al. (2020). *Retrieval-Augmented Generation for Knowledge-Intensive NLP Tasks.* NeurIPS 2020. arXiv:2005.11401. https://arxiv.org/abs/2005.11401
- Yao, S., Zhao, J., Yu, D., Du, N., Shafran, I., Narasimhan, K., Cao, Y. (2023). *ReAct: Synergizing Reasoning and Acting in Language Models.* ICLR 2023. arXiv:2210.03629. https://arxiv.org/abs/2210.03629
- Schick, T., Dwivedi-Yu, J., Dessì, R., Raileanu, R., Lomeli, M., Zettlemoyer, L., Cancedda, N., Scialom, T. (2023). *Toolformer: Language Models Can Teach Themselves to Use Tools.* NeurIPS 2023. arXiv:2302.04761. https://arxiv.org/abs/2302.04761

## 5. Arsitektur dan model efisien

- Vaswani, A., Shazeer, N., Parmar, N., Uszkoreit, J., Jones, L., Gomez, A. N., Kaiser, Ł., Polosukhin, I. (2017). *Attention Is All You Need.* NeurIPS 2017. arXiv:1706.03762. https://arxiv.org/abs/1706.03762
- Kaplan, J., McCandlish, S., Henighan, T., et al. (2020). *Scaling Laws for Neural Language Models.* arXiv:2001.08361. https://arxiv.org/abs/2001.08361
- Hoffmann, J., Borgeaud, S., Mensch, A., et al. (2022). *Training Compute-Optimal Large Language Models.* arXiv:2203.15556. https://arxiv.org/abs/2203.15556
- Gu, A., Dao, T. (2023). *Mamba: Linear-Time Sequence Modeling with Selective State Spaces.* arXiv:2312.00752. https://arxiv.org/abs/2312.00752
- Ma, S., Wang, H., Ma, L., Wang, L., Wang, W., Huang, S., Dong, L., Wang, R., Xue, J., Wei, F. (2024). *The Era of 1-bit LLMs: All Large Language Models are in 1.58 Bits.* arXiv:2402.17764. https://arxiv.org/abs/2402.17764
- Ma, S., et al. (2025). *BitNet b1.58 2B4T Technical Report.* arXiv:2504.12285. https://arxiv.org/abs/2504.12285
- Frankle, J., Carbin, M. (2019). *The Lottery Ticket Hypothesis: Finding Sparse, Trainable Neural Networks.* ICLR 2019. arXiv:1803.03635. https://arxiv.org/abs/1803.03635
- Ha, D., Dai, A., Le, Q. V. (2016). *HyperNetworks.* arXiv:1609.09106. https://arxiv.org/abs/1609.09106
- Xue, L., Barua, A., Constant, N., et al. (2022). *ByT5: Towards a Token-Free Future with Pre-trained Byte-to-Byte Models.* TACL 10. arXiv:2105.13626. https://arxiv.org/abs/2105.13626

## 6. Continual learning dan benchmark

- Kirkpatrick, J., Pascanu, R., Rabinowitz, N., et al. (2017). *Overcoming catastrophic forgetting in neural networks.* PNAS 114(13), 3521–3526. https://doi.org/10.1073/pnas.1611835114
- Cobbe, K., Kosaraju, V., Bavarian, M., et al. (2021). *Training Verifiers to Solve Math Word Problems.* arXiv:2110.14168. https://arxiv.org/abs/2110.14168
- Hendrycks, D., Burns, C., Basart, S., et al. (2021). *Measuring Massive Multitask Language Understanding.* ICLR 2021. arXiv:2009.03300. https://arxiv.org/abs/2009.03300

## 7. Standar integritas dan keamanan

- NIST (2015). *FIPS PUB 180-4: Secure Hash Standard (SHS).* https://doi.org/10.6028/NIST.FIPS.180-4
- Merkle, R. C. (1987). *A Digital Signature Based on a Conventional Encryption Function.* CRYPTO '87, LNCS 293, 369–378. https://doi.org/10.1007/3-540-48184-2_32
- Tukaani. *The .xz File Format Specification* (CRC-64/XZ). https://tukaani.org/xz/xz-file-format.txt

## 8. Model MoE terkini dan benchmark (Des 2026)

- DeepSeek-AI (2024). *DeepSeek-V3 Technical Report.* arXiv:2412.19437. https://arxiv.org/abs/2412.19437
- DeepSeek-AI (2026). *DeepSeek-V4.1-Flash: Pushing the Limits of KV Cache Compression.* arXiv:2609.19969. https://arxiv.org/abs/2609.19969
- DeepSeek (2026). *Introducing DeepSeek-V4.1-Flash.* https://www.deepseek.com/en/news/deepseek-v4-1-flash/
- Moonshot AI (2025). *Kimi K2: Open Agentic Intelligence.* arXiv:2507.20534. https://arxiv.org/abs/2507.20534
- Moonshot AI (2026). *Kimi K3: Open Frontier Intelligence.* https://www.kimi.com/blog/kimi-k3
- Moonshot AI (2026). *Kimi K3.1 Pro* (model card). https://huggingface.co/moonshotai/Kimi-K3.1-Pro
- Qwen Team (2025). *Qwen3 Technical Report.* arXiv:2505.09388. https://arxiv.org/abs/2505.09388
- Qwen Team (2026). *Welcome Qwen 4: Cutting-edge intelligence on-device.* https://huggingface.co/blog/qwen4
- Z.ai (2026). *GLM-5: From Vibe Coding to Agentic Engineering.* https://z.ai/blog/glm-5 · arXiv:2602.15763. https://arxiv.org/abs/2602.15763
- Mistral AI (2026). *Mistral 5 Flash* (model card). https://docs.mistral.ai/models/model-cards/mistral-5-flash
- Raschka, S. (2026). *Mistral 5 Architecture Notes.* https://sebastianraschka.com/blog/2026/mistral-5-architecture-notes.html
- MiniMax (2026). *MiniMax M3: Frontier Coding, 1M Context, Native Multimodality.* https://www.minimax.io/blog/minimax-m3
- OpenAI (2025). *gpt-oss-120b & gpt-oss-20b Model Card.* arXiv:2508.10925. https://arxiv.org/abs/2508.10925
- Meta AI (2025). *The Llama 4 herd: The beginning of a new era of natively multimodal AI innovation.* https://ai.meta.com/blog/llama-4-Multimodal-intelligence/
- Artificial Analysis (2026). *Artificial Analysis Intelligence Index v5.1.* https://artificialanalysis.ai/evaluations/artificial-analysis-intelligence-index
- Artificial Analysis (2026). *Announcing Artificial Analysis Intelligence Index v5.1.* https://artificialanalysis.ai/articles/artificial-analysis-intelligence-index-v5-1
- Artificial Analysis (2026). *Announcing Artificial Analysis Intelligence Index v5.* https://artificialanalysis.ai/articles/artificial-analysis-intelligence-index-v5
- Artificial Analysis (2026). *Intelligence Benchmarking Methodology.* https://artificialanalysis.ai/methodology/intelligence-benchmarking
- Artificial Analysis (2026). *Announcing the Artificial Analysis Speech to Speech Index.* https://artificialanalysis.ai/articles/announcing-the-artificial-analysis-speech-to-speech-index
- Artificial Analysis (2026). *Announcing EnterpriseOps-Gym-AA.* https://artificialanalysis.ai/articles/announcing-enterpriseops-gym-aa
- Artificial Analysis (2026). *Comparison of Open Source AI Models.* https://artificialanalysis.ai/models/open-source

## 9. Engine–Substrate Decoupling (pemisahan mesin logika dari substrat pengetahuan)

- Davis, R., Buchanan, B., Shortliffe, E. (1977). *Production Rules as a Representation for a Knowledge-Based Consultation Program.* Artificial Intelligence, 8(1), 15–45. (MYCIN; pemisahan knowledge base dari inference engine) https://doi.org/10.1016/0004-3702(77)90003-0
- Buchanan, B. G., Shortliffe, E. H. (1984). *Rule-Based Expert Systems: The MYCIN Experiments of the Stanford Heuristic Programming Project.* Addison-Wesley. (Lihat juga Stanford CS-TR-82-926, *Principles of Rule-Based Expert Systems*: http://i.stanford.edu/pub/cstr/reports/cs/tr/82/926/CS-TR-82-926.pdf)
- van Melle, W. (1981). *The EMYCIN Manual.* Stanford CS-TR-81-885. https://bitsavers.org/pdf/stanford/Stanford_CS_TR_Collection_2025-12-12/PDF/1981/CS-TR-81-885_The_Emycin_Manual_198110.pdf
- Karpas, E., Abend, O., Belinkov, Y., et al. (2022). *MRKL Systems: A modular, neuro-symbolic architecture that combines large language models, external knowledge sources and discrete reasoning.* arXiv:2205.00445. https://arxiv.org/abs/2205.00445
- Khandelwal, U., Levy, O., Jurafsky, D., Zettlemoyer, L., Lewis, M. (2020). *Generalization through Memorization: Nearest Neighbor Language Models.* ICLR 2020. arXiv:1911.00172. https://arxiv.org/abs/1911.00172
- Borgeaud, S., Mensch, A., Hoffmann, J., et al. (2022). *Improving Language Models by Retrieving from Trillions of Tokens.* ICML 2022 (RETRO). https://proceedings.mlr.press/v162/borgeaud22a/borgeaud22a.pdf
- Lewis, P., Perez, E., Piktus, A., et al. (2020). *Retrieval-Augmented Generation for Knowledge-Intensive NLP Tasks.* NeurIPS 2020. arXiv:2005.11401. https://arxiv.org/abs/2005.11401
- *Scaling Retrieval-Based Language Models with a Trillion-Token Datastore.* NeurIPS 2024. https://proceedings.neurips.cc/paper_files/paper/2024/file/a5d8aba27dfef4e849e8cb03fb87a954-Paper-Conference.pdf
- *To Memorize or to Retrieve: Scaling the Interaction Between Pretraining and Retrieval.* arXiv:2604.00715 (2026). https://arxiv.org/abs/2604.00715
- *SR-CIS: Self-Reflective Incremental System with Decoupled Memory and Reasoning.* arXiv:2408.01970. https://arxiv.org/abs/2408.01970
- *IMRDF: A Training-Free Framework for Memory-Reasoning Decoupling in Large Language Models.* 2026. https://dl.acm.org/doi/10.1007/978-981-92-3426-4_25
- *Decoupling Memory and Generation: A Neurologically-Inspired Architecture for Eliminating Factual Hallucinations in AI Systems.* Zenodo, 2026. https://zenodo.org/records/20594610
- *Thrill-K Architecture: Towards a Solution to the Problem of Knowledge Based Understanding.* arXiv:2303.12084. https://arxiv.org/abs/2303.12084

## 10. GPT-Ada, MirrorCode, dan JEPA (2026)

- OpenAI (2026). *Introducing OpenAI Voyager* (GPT-Ada). https://openai.com/index/voyager/
- OpenAI (2026). *Addendum to GPT-6.3 Astra System Card: GPT-Ada.* https://deploymentsafety.openai.com/gpt-ada
- Epoch AI (2026). *GPT-Ada* (model page). https://epoch.ai/models/gpt-ada
- Epoch AI (2026). *MirrorCode: AI can rebuild entire programs from behavior alone.* arXiv:2606.30182. https://arxiv.org/abs/2606.30182 · https://epoch.ai/benchmarks/mirrorcode
- *VL-JEPA: Joint Embedding Predictive Architecture for Vision-language.* ICLR 2026. arXiv:2512.10942. https://arxiv.org/abs/2512.10942
- *LeWorldModel: Stable End-to-End Joint-Embedding Predictive Architecture from Pixels.* arXiv:2603.19312. https://arxiv.org/abs/2603.19312
- Sun, J., et al. (2026). *SADL* (loss anti-collapse untuk JEPA). https://github.com/zju3dv/sadl

## 11. Bobot sub-ternary, logic gate, bare-metal

- Ma, S., et al. (2024). *The Era of 1-bit LLMs: All Large Language Models are in 1.58 Bits.* arXiv:2402.17764. https://arxiv.org/abs/2402.17764
- *Atomic-1Bit: bare-metal inference engine for 1.58-bit ternary models.* https://github.com/guirguispierre/Atomic-1Bit
- *MLX-QUANT: native ternary (BitNet b1.58) Metal kernels.* https://github.com/8b-is/MLX-QUANT
- *Ankhdjet: An Open-Source Compiler for Mask-Programmed Ternary Compute-in-ROM.* arXiv:2608.26206. https://arxiv.org/abs/2608.26206
- *TernaryCore Track A: BitNet b1.58 inference accelerator (Arty A7-100T).* https://raw.githubusercontent.com/Ternarycore/ternarycore/refs/heads/main/DEVKIT.md
- *TLG2LUT6: Threshold Logic Mapping for Sub-Nanosecond Binary Neural Network Inference.* GLSVLSI 2026. https://dl.acm.org/doi/full/10.1145/3787109.3815278
- *LILogic Net: Compact Logic Gate Networks with Learnable Connectivity.* CVPRW 2026. https://openaccess.thecvf.com/content/CVPR2026W/ECV/papers/Fojcik_LILogic_Net_Compact_Logic_Gate_Networks_with_Learnable_Connectivity_for_CVPRW_2026_paper.pdf
- *Light Differentiable Logic Gate Networks.* ICLR 2026. https://proceedings.iclr.cc/paper_files/paper/2026/file/6d8910336fe8a0eee83f2fa660347147-Paper-Conference.pdf
- *BitLogic: A Framework for Gradient-Based LUT-Native Neural Networks.* arXiv:2602.07400. https://arxiv.org/html/2602.07400v2
- *Polynomial Surrogate Training for Differentiable Ternary Logic Gate Networks.* arXiv:2603.00302. https://arxiv.org/abs/2603.00302
- *First Demonstration of Ternary Logic Circuits in Commercial 180-nm CMOS Technology.* ISCAS 2026. https://doi.org/10.1109/iscas66217.2026.11562696
- *FPGA Implementation and Evaluation of a Single-Trit Ternary ALU.* GCON 2026. https://doi.org/10.1109/gcon69192.2026.11648393

## 12. Induksi bobot sub-ternary & logic gate (tambahan 2026-12-25)

- Georganas, E., Heinecke, A., Dubey, P. (2026). *Breaking the 1.58-bit Barrier for Ternary LLMs* (BITCOS). arXiv:2609.16338. https://arxiv.org/abs/2609.16338
- Gu, H., et al. (2025/2026). *BTC-LLM: Efficient Sub-1-Bit LLM Quantization via Learnable Transformation and Binary Codebook.* arXiv:2506.12040. https://arxiv.org/abs/2506.12040
- Chong, H., Kim, D., Kim, C., Choi, M. (2026). *NanoQuant: Efficient Sub-1-Bit Quantization of Large Language Models.* ICML 2026. https://icml.cc/virtual/2026/poster/61392
- Elser, V., Lal, M. K. (2026). *Learning with Boolean threshold functions.* arXiv:2602.17493. https://arxiv.org/abs/2602.17493
- *Binary Neural Networks for Large Language Model: A Survey.* arXiv:2502.19008. https://arxiv.org/html/2502.19008v1
- Sakr, F., et al. (2024). *CBin-NN: An Inference Engine for Binarized Neural Networks.* Electronics 13(9), 1624. https://www.mdpi.com/2079-9292/13/9/1624
- *Inside Llm.asm: How Bare-Metal X86-64 Assembly Beats...* https://codesource.io/blog/inside-llm-asm-bare-metal-x86-64-assembly-llm-inference
- *Light Differentiable Logic Gate Networks.* ICLR 2026. https://proceedings.iclr.cc/paper_files/paper/2026/file/6d8910336fe8a0eee83f2fa660347147-Paper-Conference.pdf
- *LILogic Net: Compact Logic Gate Networks with Learnable Connectivity.* CVPRW 2026. https://openaccess.thecvf.com/content/CVPR2026W/ECV/papers/Fojcik_LILogic_Net_Compact_Logic_Gate_Networks_with_Learnable_Connectivity_for_CVPRW_2026_paper.pdf
- *BitLogic: A Framework for Gradient-Based LUT-Native Neural Networks.* arXiv:2602.07400. https://arxiv.org/html/2602.07400v2
- *TLG2LUT6: Threshold Logic Mapping for Sub-Nanosecond Binary Neural Network Inference.* GLSVLSI 2026. https://dl.acm.org/doi/full/10.1145/3787109.3815278
- Granmo, O.-C. (2018). *The Tsetlin Machine.* arXiv:1804.01508. https://arxiv.org/abs/1804.01508
- *An iterative method for training multilayer networks with threshold functions.* IEEE TNN 1994. https://doi.org/10.1109/72.286926
- *Threshold Logic in a Flash.* ICCD 2019. https://www.computer.org/csdl/proceedings-article/iccd/2019/664800a550/1hrKSJrE8mY

## 13. Catatan penggunaan

- Referensi di atas adalah prior art dan landasan metode, **bukan** klaim bahwa Red Bean sudah
  membuktikan kebaruan atau keunggulan atasnya.
- Setiap klaim kebaruan Red Bean harus melalui tinjauan literatur sistematis dan perbandingan
  eksperimen yang adil (lihat `source/comparement.md` §38–42).
